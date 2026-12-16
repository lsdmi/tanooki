# frozen_string_literal: true

require 'test_helper'

module Books
  class EpubContentsPageTest < ActiveSupport::TestCase
    test 'renders a flat chapter list' do
      chapters = [chapters(:one), chapters(:two)]
      hrefs = { chapters[0].id => 'text/chapter_1.xhtml', chapters[1].id => 'text/chapter_2.xhtml' }

      html = EpubContentsPage.generate(chapters:, chapter_hrefs: hrefs)

      assert_includes html, 'Зміст'
      assert_includes html, 'class="contents-nav"'
      assert_includes html, 'href="chapter_1.xhtml"'
    end

    test 'flat list has no volume headings' do
      chapters = [chapters(:one), chapters(:two)]
      hrefs = { chapters[0].id => 'text/chapter_1.xhtml', chapters[1].id => 'text/chapter_2.xhtml' }

      html = EpubContentsPage.generate(chapters:, chapter_hrefs: hrefs)

      assert_not_includes html, 'Том'
    end

    test 'nests chapters under volume links' do
      first = chapters(:one)
      second = chapters(:two)
      first.update!(volume_number: 1, scanlator_ids: first.scanlators.ids)
      second.update!(volume_number: 2, scanlator_ids: second.scanlators.ids)
      hrefs = { first.id => 'text/chapter_1.xhtml', second.id => 'text/chapter_2.xhtml' }
      volume_hrefs = { 1 => 'text/volume_1.xhtml', 2 => 'text/volume_2.xhtml' }

      html = EpubContentsPage.generate(chapters: [first, second], chapter_hrefs: hrefs, volume_hrefs:)

      assert_includes html, 'class="contents-volume" href="volume_1.xhtml">Том 1'
      assert_includes html, 'class="contents-chapter" href="chapter_1.xhtml"'
    end
  end
end
