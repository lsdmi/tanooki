# frozen_string_literal: true

require 'test_helper'

module Books
  class EpubCoverContentTest < ActiveSupport::TestCase
    test 'uses manifest href instead of inline data uri' do
      chapter = chapters(:one)

      html = EpubCoverContent.new(chapter, volume_title: 'Том 1', cover_href: '../images/cover.jpg').build

      assert_includes html, '../images/cover.jpg'
      assert_not_includes html, 'data:image'
    end

    test 'shows the version date when one is given' do
      html = EpubCoverContent.new(chapters(:one), volume_title: 'Том 1', version_date: Date.new(2026, 9, 20)).build

      assert_includes html, 'Версія від 20 вересня 2026'
    end

    test 'has no version line for a section' do
      html = EpubCoverContent.new(chapters(:one), volume_title: 'Том 1').build

      assert_not_includes html, 'Версія від'
    end

    test 'a cover titled by the fiction does not repeat the title on a second line' do
      chapter = chapters(:one)

      html = EpubCoverContent.new(chapter, volume_title: chapter.fiction_title).build

      assert_not_includes html, 'display-title'
    end

    test 'omits image tag when cover href is missing' do
      chapter = chapters(:one)

      html = EpubCoverContent.new(chapter, volume_title: 'Том 1', cover_href: nil).build

      assert_not_includes html, '<img'
    end
  end
end
