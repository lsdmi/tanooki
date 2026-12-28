# frozen_string_literal: true

require 'test_helper'

module Audiobooks
  class PilotRankTest < ActiveSupport::TestCase
    setup do
      @previous = ENV.fetch('AUDIOBOOKS_PILOT_FICTION_ID', nil)
      ENV['AUDIOBOOKS_PILOT_FICTION_ID'] = fictions(:one).id.to_s
      @chapter = chapters(:one)
      @chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
      @chapter.save!
      AttachListenedFile.call(chapter: @chapter, file: mp3_upload, duration_seconds: 8)
    end

    teardown do
      @previous.nil? ? ENV.delete('AUDIOBOOKS_PILOT_FICTION_ID') : ENV['AUDIOBOOKS_PILOT_FICTION_ID'] = @previous
    end

    test 'leaving most_reads does not hide ready pilot audio' do
      fictions(:one).update_columns(views: 0)

      assert Delivery.available?(@chapter.reload)
      assert_equal fictions(:one), Pilot.fiction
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
