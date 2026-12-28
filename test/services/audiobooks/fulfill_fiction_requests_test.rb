# frozen_string_literal: true

require 'test_helper'

module Audiobooks
  class FulfillFictionRequestsTest < ActiveSupport::TestCase
    setup do
      @fiction = fictions(:one)
      @first = chapters(:one)
      @second = chapters(:two)
      prepare(@first)
      prepare(@second)
      @alice = users(:user_two)
      @bob = users(:user_one_one_zero)
      @alice.update!(site_credits: 1)
      @bob.update!(site_credits: 1)
      RequestFiction.call(user: @alice, fiction: @fiction)
      RequestFiction.call(user: @bob, fiction: @fiction)
    end

    test 'upload leaves fiction requests pending' do
      AttachListenedFile.call(chapter: @first, file: mp3_upload, duration_seconds: 8)

      assert_equal 2, AudiobookRequest.pending.count
      assert_equal 0, AudiobookEntitlement.count
    end

    test 'fulfilling after a batch opens every ready chapter for each requester' do
      AttachListenedFile.call(chapter: @first, file: mp3_upload, duration_seconds: 8)
      AttachListenedFile.call(chapter: @second, file: mp3_upload, duration_seconds: 8)

      result = FulfillFictionRequests.call(fiction: @fiction)

      assert result.ok
      assert_equal [2, 0, 4], [result.count, AudiobookRequest.pending.count, AudiobookEntitlement.count]
    end

    test 'a later ready chapter stays closed until another request' do
      AttachListenedFile.call(chapter: @first, file: mp3_upload, duration_seconds: 8)
      FulfillFictionRequests.call(fiction: @fiction)
      AttachListenedFile.call(chapter: @second, file: mp3_upload, duration_seconds: 8)

      assert_not AudiobookEntitlement.exists?(user: @alice, chapter: @second)
    end

    private

    def prepare(chapter)
      chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
      chapter.save!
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
