# frozen_string_literal: true

require 'test_helper'

module Audiobooks
  class AdminTraceTest < ActiveSupport::TestCase
    setup do
      @chapter = chapters(:one)
      @chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
      @chapter.save!
    end

    test 'counts pending requests as the owner queue' do
      member = users(:user_two)
      member.update!(site_credits: 1)
      RequestFiction.call(user: member, fiction: @chapter.fiction)

      assert_equal 1, AdminTrace.call.queue
    end

    test 'counts ready and failed audio rows' do
      AttachListenedFile.call(chapter: @chapter, file: mp3_upload, duration_seconds: 8)
      failed = ChapterAudio.create!(chapter: chapters(:two))
      failed.mark_failed!('empty')

      snapshot = AdminTrace.call

      assert_equal [1, 1], [snapshot.ready, snapshot.failed]
    end

    test 'sums char_count of ready files generated this month' do
      AttachListenedFile.call(chapter: @chapter, file: mp3_upload, duration_seconds: 8)
      this_month = @chapter.chapter_audio.char_count
      older = ready_audio(chapters(:two))
      older.update_columns(generated_at: 2.months.ago)

      assert_equal this_month, AdminTrace.call.month_chars
    end

    private

    def ready_audio(chapter)
      chapter.content = "<p>#{'Інший текст для озвучки розділу. ' * 40}</p>"
      chapter.save!
      AttachListenedFile.call(chapter:, file: mp3_upload, duration_seconds: 8)
      chapter.chapter_audio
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
