# frozen_string_literal: true

require 'test_helper'

module Audiobooks
  class RequestFictionTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_two)
      @user.update!(site_credits: 1)
      @fiction = fictions(:two)
      @chapter = chapters(:three)
      @chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
      @chapter.scanlator_ids = [scanlators(:one).id]
      @chapter.save!
    end

    test 'spends one credit and opens a pending fiction request without unlocking yet' do
      result = RequestFiction.call(user: @user, fiction: @fiction)

      assert_spent_request(result)
    end

    test 'a licensed fiction is not taken' do
      @fiction.update!(licensed_at: 1.day.ago, license_publisher: 'Видавництво Тест')

      result = RequestFiction.call(user: @user, fiction: @fiction)

      assert_not result.ok
      assert_equal 1, @user.reload.site_credits
      assert_equal 0, AudiobookRequest.count
    end

    test 'a request does not mark audio ready without a file' do
      RequestFiction.call(user: @user, fiction: @fiction)

      assert_nil @chapter.reload.chapter_audio
    end

    test 'repeat request on the same fiction does not spend again' do
      RequestFiction.call(user: @user, fiction: @fiction)
      @user.update!(site_credits: 1)

      result = RequestFiction.call(user: @user.reload, fiction: @fiction)

      assert_repeat_request(result)
    end

    test 'a fiction with ready audio can still be requested for later chapters' do
      AttachListenedFile.call(chapter: @chapter, file: mp3_upload, duration_seconds: 8)

      result = RequestFiction.call(user: @user, fiction: @fiction)

      assert result.ok
      assert_equal 0, @user.reload.site_credits
      assert_equal 0, AudiobookEntitlement.where(user: @user).count
    end

    private

    def assert_spent_request(result)
      entry = @user.reload.site_credit_ledger_entries.last

      assert result.ok
      assert_equal [0, true], [@user.site_credits, result.request.pending?]
      assert_equal([-1, 'spend_audiobook_request'], [entry.delta, entry.reason])
    end

    def assert_repeat_request(result)
      assert result.ok
      assert_equal [1, 0], [@user.reload.site_credits, AudiobookEntitlement.where(user: @user).count]
    end

    def mp3_upload
      {
        io: file_fixture('chapter_audio.mp3').open,
        filename: 'chapter_audio.mp3',
        content_type: 'audio/mpeg'
      }
    end
  end
end
