# frozen_string_literal: true

require 'test_helper'

module Books
  class FictionEpubEligibilityTest < ActiveSupport::TestCase
    setup do
      @fiction = fictions(:one)
      @fiction.update_columns(completed_at: 1.day.ago)
      Library::RequestMemo.reset
    end

    test 'a finished, unlicensed fiction with allowed chapters is eligible' do
      eligibility = FictionEpubEligibility.new(@fiction)

      assert_predicate eligibility, :eligible?
      assert_nil eligibility.reason
    end

    test 'the kill switch turns every fiction off' do
      with_kill_switch('true') { assert_reason :disabled }
    end

    test 'the kill switch is off by default and for a false value' do
      with_kill_switch('false') { assert_predicate FictionEpubEligibility.new(@fiction), :eligible? }
    end

    test 'an unfinished fiction is not eligible' do
      @fiction.update_columns(completed_at: nil)

      assert_reason :not_finished
    end

    test 'a licensed fiction is not eligible' do
      @fiction.update_columns(licensed_at: 1.day.ago, license_publisher: 'Видавництво Тест')

      assert_reason :licensed
    end

    test 'a fiction without listed chapters is not eligible' do
      @fiction.chapters.update_all(status: Chapter.statuses[:draft])

      assert_reason :no_chapters
    end

    test 'chapters without any text are not eligible' do
      ActionText::RichText.where(record_type: 'Chapter', name: 'content').delete_all

      assert_reason :no_chapters
    end

    test 'a team that switched conversion off blocks the whole fiction' do
      scanlators(:one).update_columns(convertable: false)

      assert_reason :forbidden
    end

    test 'alternative translations of the same chapter are not eligible' do
      chapters(:two).update_columns(number: chapters(:one).number)

      assert_reason :duplicates
    end

    test 'the size limit is inclusive' do
      chapters(:one).update_columns(body_bytes: FictionEpubEligibility::MAX_BYTES - chapters(:two).body_bytes)

      assert_predicate FictionEpubEligibility.new(@fiction), :eligible?

      Library::RequestMemo.reset
      chapters(:one).update_columns(body_bytes: FictionEpubEligibility::MAX_BYTES - chapters(:two).body_bytes + 1)

      assert_reason :too_large
    end

    test 'the chapter limit is inclusive' do
      limit = FictionEpubEligibility::MAX_CHAPTERS

      EpubDownloadPermission.stub(:allowed?, true) do
        assert_predicate eligibility_with_chapters(limit), :eligible?
        assert_equal :too_many_chapters, eligibility_with_chapters(limit + 1).reason
      end
    end

    test 'the chapter list ignores the signed-in viewer so the shared file never carries team-only chapters' do
      Library::ChapterCatalog.stub(:listed_chapters_with_scanlators, lambda { |_fiction, viewer:|
        assert_nil viewer
        [chapters(:one)]
      }) do
        FictionEpubEligibility.new(@fiction).chapters
      end
    end

    test 'rich_text_ids are the content texts of the listed chapters only' do
      expected = [action_text_rich_texts(:rich_text_four).id, action_text_rich_texts(:rich_text_chapter_two_content).id]

      assert_equal expected.sort, FictionEpubEligibility.new(@fiction).rich_text_ids.sort
    end

    private

    def with_kill_switch(value)
      key = FictionEpubEligibility::KILL_SWITCH_ENV
      previous = ENV.fetch(key, nil)
      ENV[key] = value
      yield
    ensure
      previous.nil? ? ENV.delete(key) : ENV[key] = previous
    end

    def assert_reason(reason)
      eligibility = FictionEpubEligibility.new(@fiction)

      assert_not eligibility.eligible?
      assert_equal reason, eligibility.reason
    end

    def eligibility_with_chapters(count)
      chapters = Array.new(count) { |index| Struct.new(:number, :volume_number, :body_bytes).new(index + 1, nil, 0) }
      FictionEpubEligibility.new(@fiction).tap do |eligibility|
        eligibility.instance_variable_set(:@chapters, chapters)
        eligibility.instance_variable_set(:@rich_text_ids, [1])
      end
    end
  end
end
