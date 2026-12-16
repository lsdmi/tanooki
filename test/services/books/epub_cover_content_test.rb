# frozen_string_literal: true

require 'test_helper'

module Books
  class EpubCoverContentTest < ActiveSupport::TestCase
    test 'renders the editorial title-page hierarchy without cover art' do
      chapter = chapters(:one)
      html = EpubCoverContent.new(chapter, volume_title: 'Том 1').build

      assert_includes html, 'class="kicker"'
      assert_includes html, 'class="title"'
      assert_not_includes html, '<img'
    end

    test 'drops the old flat-ui class names' do
      html = EpubCoverContent.new(chapters(:one), volume_title: 'Том 1').build

      assert_not_includes html, 'class="fiction-title"'
      assert_not_includes html, 'class="disclaimer"'
      assert_not_includes html, 'class="display-title"'
    end

    test 'links the source to the fiction canonical url with a clear label' do
      chapter = chapters(:one)
      html = EpubCoverContent.new(chapter, volume_title: 'Том 1').build

      assert_includes html, %(/fictions/#{chapter.fiction_slug}")
      assert_includes html, 'Джерело на Баці'
    end

    test 'lists author and translators as bare names' do
      html = EpubCoverContent.new(chapters(:one), volume_title: 'Том 1').build

      assert_includes html, 'class="meta"'
      assert_not_includes html, 'class="meta-label"'
    end

    test 'omits author and translator labels from the meta line' do
      html = EpubCoverContent.new(chapters(:one), volume_title: 'Том 1').build

      assert_not_includes html, 'автор'
      assert_not_includes html, 'переклад'
    end

    test 'keeps the subtitle for volumes' do
      html = EpubCoverContent.new(chapters(:one), volume_title: 'Том 1').build

      assert_includes html, 'class="subtitle">Том 1'
    end

    test 'leaves legal and version copy off the title page' do
      html = EpubCoverContent.new(chapters(:one), volume_title: 'Том 1').build

      assert_not_includes html, 'class="legal"'
      assert_not_includes html, 'class="version"'
    end

    test 'a cover titled by the fiction does not repeat the title on a second line' do
      chapter = chapters(:one)

      html = EpubCoverContent.new(chapter, volume_title: chapter.fiction_title).build

      assert_not_includes html, 'class="subtitle"'
    end
  end
end
