# frozen_string_literal: true

require 'test_helper'

module Audiobooks
  class PilotTest < ActiveSupport::TestCase
    setup do
      @previous = ENV.fetch('AUDIOBOOKS_PILOT_FICTION_ID', nil)
      ENV['AUDIOBOOKS_PILOT_FICTION_ID'] = fictions(:one).id.to_s
      @chapter = chapters(:one)
      @chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
      @chapter.save!
    end

    teardown do
      @previous.nil? ? ENV.delete('AUDIOBOOKS_PILOT_FICTION_ID') : ENV['AUDIOBOOKS_PILOT_FICTION_ID'] = @previous
    end

    test 'next unfinished pilot chapter skips a ready file' do
      assert_equal @chapter, Pilot.next_chapter

      AttachListenedFile.call(chapter: @chapter, file: mp3_upload, duration_seconds: 8)

      assert_not_equal @chapter, Pilot.next_chapter
    end

    test 'volume chapters win over unvolumed leftovers when both exist' do
      later = chapters(:two)
      later.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
      later.update!(volume_number: 1)

      assert_equal later, Pilot.next_chapter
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
