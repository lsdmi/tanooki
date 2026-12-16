# frozen_string_literal: true

require 'test_helper'

module Books
  class EpubMediaPlaceholdersTest < ActiveSupport::TestCase
    test 'replaces iframe with linked placeholder when chapter url given' do
      html = %(<p>Before</p><iframe src="https://www.youtube.com/embed/x" width="560"></iframe><p>After</p>)
      url = 'https://baka.in.ua/chapters/example'

      result = EpubMediaPlaceholders.call(html, chapter_url: url)

      assert_includes result, %(href="#{url}")
      assert_no_match(/<iframe/i, result)
      assert_includes result, I18n.t('books.epub.media_placeholder')
    end

    test 'keeps surrounding paragraphs when replacing iframe' do
      html = %(<p>Before</p><iframe src="https://www.youtube.com/embed/x"></iframe><p>After</p>)

      result = EpubMediaPlaceholders.call(html, chapter_url: 'https://baka.in.ua/x')

      assert_includes result, '<p>Before</p>'
      assert_includes result, '<p>After</p>'
      assert_includes result, '<span class="epub-media-placeholder">'
    end

    test 'replaces video and embed without a link when url missing' do
      html = '<video src="a.mp4"></video><embed src="b.swf" />'

      result = EpubMediaPlaceholders.call(html)

      assert_equal 2, result.scan('epub-media-placeholder').size
      assert_no_match(/<video|<embed/i, result)
      assert_no_match(/href=/, result)
    end

    test 'returns original html when no media tags present' do
      html = '<p>Plain</p>'

      assert_equal html, EpubMediaPlaceholders.call(html, chapter_url: 'https://baka.in.ua/x')
    end
  end
end
