# frozen_string_literal: true

require 'test_helper'

module Books
  class EpubChapterHtmlMediaTest < ActiveSupport::TestCase
    ChapterContent = Struct.new(:body, keyword_init: true)
    Chapter = Struct.new(:display_title_no_volume, :title, :content, :slug, keyword_init: true)
    HtmlBody = Struct.new(:html) do
      def to_html
        html
      end
    end

    test 'replaces iframe with media placeholder and strips html comments' do
      body = '<!-- BEGIN noise --><p>Ok</p><iframe src="https://www.youtube.com/embed/x"></iframe>'
      chapter = Chapter.new(
        display_title_no_volume: 'Test',
        title: nil,
        slug: 'test-chapter',
        content: ChapterContent.new(body: HtmlBody.new(body))
      )
      html = EpubChapterBodies.stub(:raw_html, body) { EpubChapterHtml.html(chapter) }

      assert_includes html, '<p>Ok</p>'
      assert_includes html, 'epub-media-placeholder'
      assert_no_match(/<iframe|<!--/i, html)
    end
  end
end
