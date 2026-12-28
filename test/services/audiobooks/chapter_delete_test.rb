# frozen_string_literal: true

require 'test_helper'

module Audiobooks
  class ChapterDeleteTest < ActiveSupport::TestCase
    setup do
      @chapter = chapters(:one)
      @chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
      @chapter.save!
    end

    test 'deleting a chapter hides delivery and keeps the file' do
      AttachListenedFile.call(chapter: @chapter, file: mp3_upload, duration_seconds: 8)
      blob_id = @chapter.chapter_audio.file.blob.id

      @chapter.destroy

      audio = ChapterAudio.find_by!(chapter_id: @chapter.id)
      deleted = Chapter.with_deleted.find(@chapter.id)

      assert_equal [true, blob_id, false], [audio.ready?, audio.file.blob.id, Delivery.available?(deleted)]
    end

    test 'hard-deleting a chapter purges its audio' do
      AttachListenedFile.call(chapter: @chapter, file: mp3_upload, duration_seconds: 8)

      Chapter.with_deleted.find(@chapter.id).really_destroy!

      assert_nil ChapterAudio.find_by(chapter_id: @chapter.id)
    end

    test 'deleting a chapter keeps a pending fiction request and entitlements' do
      user = users(:user_two)
      user.update!(site_credits: 1)
      RequestFiction.call(user:, fiction: @chapter.fiction)
      AudiobookEntitlement.create!(user: users(:user_one), chapter: @chapter)

      @chapter.destroy

      assert_equal [0, 1, 1], [user.reload.site_credits, AudiobookRequest.pending.count, AudiobookEntitlement.count]
    end

    private

    def mp3_upload
      {
        io: file_fixture('chapter_audio.mp3').open,
        filename: 'chapter_audio.mp3',
        content_type: 'audio/mpeg'
      }
    end
  end
end
