# frozen_string_literal: true

require 'test_helper'

module Books
  class EpubChapterUrlTest < ActiveSupport::TestCase
    test 'builds canonical chapter url from slug' do
      chapter = chapters(:one)

      assert_equal "https://baka.in.ua/chapters/#{chapter.slug}", EpubChapterUrl.call(chapter)
    end

    test 'returns nil without slug' do
      chapter = Struct.new(:slug).new(nil)

      assert_nil EpubChapterUrl.call(chapter)
    end
  end
end
