# frozen_string_literal: true

require 'test_helper'

module Books
  class EpubTocTest < ActiveSupport::TestCase
    test 'flat toc when only one volume is present' do
      chapters = [chapters(:one), chapters(:two)]
      chapters.each { |chapter| chapter.update!(volume_number: 1, scanlator_ids: chapter.scanlators.ids) }
      hrefs = { chapters[0].id => 'text/chapter_1.xhtml', chapters[1].id => 'text/chapter_2.xhtml' }
      book = book_with_chapters(hrefs.values)

      EpubToc.apply!(book, chapters:, chapter_hrefs: hrefs)

      assert_equal(
        [
          { link: 'text/chapter_1.xhtml', text: EpubChapterHtml.title(chapters[0]), level: 1 },
          { link: 'text/chapter_2.xhtml', text: EpubChapterHtml.title(chapters[1]), level: 1 }
        ],
        toc_rows(book)
      )
    end

    test 'nests chapters under volume labels pointing at volume pages' do
      first = chapters(:one)
      second = chapters(:two)
      first.update!(volume_number: 1, scanlator_ids: first.scanlators.ids)
      second.update!(volume_number: 2, scanlator_ids: second.scanlators.ids)
      hrefs = { first.id => 'text/chapter_1.xhtml', second.id => 'text/chapter_2.xhtml' }
      volume_hrefs = { 1 => 'text/volume_1.xhtml', 2 => 'text/volume_2.xhtml' }
      book = book_with_chapters([*volume_hrefs.values, *hrefs.values])

      EpubToc.apply!(book, chapters: [first, second], chapter_hrefs: hrefs, volume_hrefs:)

      assert_equal(
        [
          { link: 'text/volume_1.xhtml', text: 'Том 1', level: 1 },
          { link: 'text/chapter_1.xhtml', text: EpubChapterHtml.title(first), level: 2 },
          { link: 'text/volume_2.xhtml', text: 'Том 2', level: 1 },
          { link: 'text/chapter_2.xhtml', text: EpubChapterHtml.title(second), level: 2 }
        ],
        toc_rows(book)
      )
    end

    private

    def book_with_chapters(hrefs)
      book = GEPUB::Book.new
      book.identifier = 'https://baka.in.ua/test'
      book.ordered do
        hrefs.each do |href|
          book.add_item(href, content: StringIO.new('<html xmlns="http://www.w3.org/1999/xhtml"><body></body></html>'))
        end
      end
      book
    end

    def toc_rows(book)
      book.instance_variable_get(:@toc).map do |row|
        href = row[:item].href
        href = "#{href}##{row[:id]}" if row[:id].present?
        { link: href, text: row[:text], level: row[:level] }
      end
    end
  end
end
