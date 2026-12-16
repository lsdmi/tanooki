# frozen_string_literal: true

require 'test_helper'

module Books
  class EpubColophonPageTest < ActiveSupport::TestCase
    test 'includes brand and colophon title' do
      html = EpubColophonPage.generate(chapters(:one))

      assert_includes html, 'Бака'
      assert_includes html, 'Про цей файл'
    end

    test 'links the source and keeps the full legal notice' do
      chapter = chapters(:one)
      html = EpubColophonPage.generate(chapter)

      assert_includes html, %(/fictions/#{chapter.fiction_slug}")
      assert_includes html, 'зв\'яжіться з нами'
    end

    test 'omits version when none is given' do
      html = EpubColophonPage.generate(chapters(:one))

      assert_not_includes html, 'Версія від'
    end

    test 'shows the version date when one is given' do
      html = EpubColophonPage.generate(chapters(:one), version_date: Date.new(2026, 9, 20))

      assert_includes html, 'Версія від 20 вересня 2026'
    end
  end
end
