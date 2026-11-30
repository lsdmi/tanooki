# frozen_string_literal: true

require 'test_helper'

class EpubExportRequestSharedTest < ActiveSupport::TestCase
  setup do
    @fiction = fictions(:one)
    @fiction.update_columns(completed_at: 1.day.ago)
    Library::RequestMemo.reset
    @eligibility = Books::FictionEpubEligibility.new(@fiction)
  end

  test 'a shared request needs no user and is tied to the fiction' do
    export, created = EpubExportRequest.find_or_create_shared_for!(@eligibility)

    assert created
    assert_nil export.user_id
    assert_equal @fiction.id, export.fiction_id
  end

  test 'a shared request keeps the chapter content and the fingerprint it was given' do
    export, = EpubExportRequest.find_or_create_shared_for!(@eligibility)

    assert_equal @eligibility.rich_text_ids.sort, export.rich_text_ids
    assert_equal shared_fingerprint, export.content_fingerprint
  end

  test 'a shared request lives for the shared TTL' do
    export, = EpubExportRequest.find_or_create_shared_for!(@eligibility)

    assert_in_delta EpubExportRequest::SHARED_TTL.from_now, export.expires_at, 5.seconds
  end

  test 'a personal request still needs a user' do
    export = EpubExportRequest.new(rich_text_ids: [1])

    assert_not export.valid?
    assert_includes export.errors.attribute_names, :user
  end

  test 'a second reader joins the build in flight instead of starting another' do
    first, = EpubExportRequest.find_or_create_shared_for!(@eligibility)

    assert_no_difference('EpubExportRequest.count') do
      second, created = EpubExportRequest.find_or_create_shared_for!(fresh_eligibility)

      assert_equal first.id, second.id
      assert_not created
    end
  end

  test 'a ready file is returned without a new build' do
    first, = EpubExportRequest.find_or_create_shared_for!(@eligibility)
    first.update!(status: :ready, filename: 'book.epub', built_at: Time.current)
    first.file.attach(io: StringIO.new('epub'), filename: 'book.epub', content_type: 'application/epub+zip',
                      identify: false)

    assert_no_difference('EpubExportRequest.count') do
      found, created = EpubExportRequest.find_or_create_shared_for!(fresh_eligibility)

      assert_equal first.id, found.id
      assert_not created
    end
  end

  test 'a failed build is not joined' do
    first, = EpubExportRequest.find_or_create_shared_for!(@eligibility)
    first.update!(status: :failed, error_message: 'boom')

    second, created = EpubExportRequest.find_or_create_shared_for!(fresh_eligibility)

    assert created
    assert_not_equal first.id, second.id
  end

  test 'a queued build whose job is long gone is not joined' do
    first, = EpubExportRequest.find_or_create_shared_for!(@eligibility)
    first.update_columns(created_at: (EpubExportRequest::STALE_QUEUED_SHARED_AFTER + 1.minute).ago)

    second, created = EpubExportRequest.find_or_create_shared_for!(fresh_eligibility)

    assert created
    assert_not_equal first.id, second.id
  end

  test 'a saturated worker gets no new build' do
    EpubExportRequest.find_or_create_shared_for!(@eligibility)
    fill_shared_slots(EpubExportRequest::MAX_IN_FLIGHT_SHARED - 1)

    assert_equal [nil, false], EpubExportRequest.find_or_create_shared_for!(other_fiction_eligibility)
  end

  test 'a running build can still be joined when the worker is saturated' do
    first, = EpubExportRequest.find_or_create_shared_for!(@eligibility)
    fill_shared_slots(EpubExportRequest::MAX_IN_FLIGHT_SHARED - 1)

    assert_equal [first, false], EpubExportRequest.find_or_create_shared_for!(fresh_eligibility)
  end

  private

  def fresh_eligibility
    Library::RequestMemo.reset
    Books::FictionEpubEligibility.new(@fiction.reload)
  end

  def shared_fingerprint(eligibility = @eligibility)
    EpubExportRequest.shared_fingerprint(
      fiction: eligibility.fiction, rich_text_ids: eligibility.rich_text_ids, chapters: eligibility.chapters
    )
  end

  def fill_shared_slots(count)
    count.times do |index|
      EpubExportRequest.create!(fiction_id: fictions(:two).id, rich_text_ids: [900_000 + index],
                                content_fingerprint: "filler-#{index}", status: :queued)
    end
  end

  def other_fiction_eligibility
    other = fictions(:two)
    other.update_columns(completed_at: 1.day.ago)
    Books::FictionEpubEligibility.new(other)
  end
end
