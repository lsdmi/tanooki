# frozen_string_literal: true

require 'test_helper'

module Audiobooks
  class WriteInboxTest < ActiveSupport::TestCase
    setup do
      @chapter = chapters(:one)
      @chapter.content = '<p>Перший абзац історії.</p>'
      @dir = Pathname(Dir.mktmpdir('audiobooks-test-inbox-'))
    end

    teardown { FileUtils.remove_entry(@dir) if @dir }

    test 'writes narration text that starts with the work title and reader credit' do
      path = WriteInbox.call(@chapter, dir: @dir)
      blocks = path.read.split("\n\n")

      assert_equal 'Test Fiction.', blocks[0]
      assert_equal NarrationText::READER_CREDIT, blocks[1]
      assert_equal "#{@chapter.display_title}.", blocks[2]
    end

    test 'refuses a chapter whose cleaned text is empty' do
      @chapter.content = '<p><img src="/pic.jpg"></p>'

      error = assert_raises(ArgumentError) { WriteInbox.call(@chapter, dir: @dir) }
      assert_equal NarrationText::EMPTY_REASON, error.message
    end
  end
end
