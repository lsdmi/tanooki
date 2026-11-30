# frozen_string_literal: true

require 'test_helper'

# The shared file is reused only while its fingerprint matches, so anything that changes the book must change it.
class EpubExportRequestSharedFingerprintTest < ActiveSupport::TestCase
  setup do
    @fiction = fictions(:one)
    @fiction.update_columns(completed_at: 1.day.ago)
    Library::RequestMemo.reset
  end

  test 'an edited chapter changes the fingerprint, so the old file is not reused' do
    before = shared_fingerprint
    chapters(:one).update_columns(updated_at: 1.minute.from_now)

    assert_not_equal before, shared_fingerprint(fresh_eligibility)
  end

  test 'a new chapter changes the fingerprint' do
    before = shared_fingerprint
    chapters(:three).update_columns(fiction_id: @fiction.id, number: 3)
    ActionText::RichText.create!(record: chapters(:three), name: 'content', body: 'text')

    assert_not_equal before, shared_fingerprint(fresh_eligibility)
  end

  test 'a renamed fiction changes the fingerprint' do
    before = shared_fingerprint
    @fiction.update_columns(title: 'Нова назва')

    assert_not_equal before, shared_fingerprint(fresh_eligibility)
  end

  private

  def shared_fingerprint(eligibility = Books::FictionEpubEligibility.new(@fiction))
    EpubExportRequest.shared_fingerprint(
      fiction: eligibility.fiction, rich_text_ids: eligibility.rich_text_ids, chapters: eligibility.chapters
    )
  end

  def fresh_eligibility
    Library::RequestMemo.reset
    Books::FictionEpubEligibility.new(@fiction.reload)
  end
end
