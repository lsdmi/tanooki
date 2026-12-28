# frozen_string_literal: true

require 'test_helper'

module Audiobooks
  class AttachListenedFileTest < ActiveSupport::TestCase
    setup do
      @chapter = chapters(:one)
      @chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
      @chapter.save!
    end

    test 'upload without going through mark_ready leaves status not ready' do
      audio = ChapterAudio.create!(chapter: @chapter)

      assert_not_predicate audio, :ready?
      assert_not_predicate audio.file, :attached?
    end

    test 'listened mp3 stores voice, char count, duration, and ready' do
      result = AttachListenedFile.call(
        chapter: @chapter, file: mp3_upload, duration_seconds: '12'
      )
      text = NarrationText.call(@chapter)

      assert result.ok
      assert_ready_metadata(result.audio, text)
    end

    private

    def assert_ready_metadata(audio, text)
      assert_predicate audio, :ready?
      assert_equal ElevenLabsTts::VOICE_ID, audio.voice
      assert_equal text.length, audio.char_count
      assert_equal 12, audio.duration_seconds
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
