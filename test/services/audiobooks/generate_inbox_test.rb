# frozen_string_literal: true

require 'test_helper'

module Audiobooks
  class GenerateInboxTest < ActiveSupport::TestCase
    class FakeTts
      attr_reader :calls

      def initialize
        @calls = []
      end

      def call(text, previous_text: nil, next_text: nil)
        @calls << { text:, previous_text:, next_text: }
        "mp3:#{text}"
      end
    end

    setup do
      @dir = Pathname(Dir.mktmpdir('audiobooks-test-generate-'))
      basename = @dir.basename.to_s
      @inbox = @dir.join("#{basename}.txt")
      @inbox.write("Перший абзац.\n")
      @outbox = GenerateInbox.default_outbox.join("#{basename}.mp3")
      FileUtils.rm_f(@outbox)
      @tts = FakeTts.new
    end

    teardown do
      FileUtils.rm_f(@outbox) if @outbox
      FileUtils.remove_entry(@dir) if @dir
    end

    test 'writes an mp3 next to the default outbox name and leaves site audio untouched' do
      path = GenerateInbox.call(@inbox, tts: @tts)

      assert_equal @outbox, path
      assert_equal 'mp3:Перший абзац.', path.binread.force_encoding('UTF-8')
      assert_nil chapters(:one).chapter_audio
    end

    test 'refuses to spend quota again when the outbox file already exists' do
      GenerateInbox.call(@inbox, tts: @tts)

      error = assert_raises(GenerateInbox::Error) { GenerateInbox.call(@inbox, tts: @tts) }
      assert_match(/already has/, error.message)
      assert_equal 1, @tts.calls.size
    end
  end
end
