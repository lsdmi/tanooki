# frozen_string_literal: true

module Books
  # Wraps a chapter in EPUB-safe XHTML (void tags, embedded +epub_content.css+).
  class EpubChapterHtml
    LARGE_CONTENT_BYTES = 1.megabyte

    class << self
      def html(chapter, book: nil, chapter_key: 'chapter', export_request_id: nil)
        xhtml_document(
          title(chapter),
          chapter_html_body(chapter, book: book, chapter_key: chapter_key, export_request_id: export_request_id)
        )
      end

      def xhtml_document(chapter_title, body)
        <<-CONTENT
        <!DOCTYPE html>
        <html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops">
        <head>
          <title>#{chapter_title}</title>
          <style>
            #{css}
          </style>
        </head>
        <body class="epub-content">
          <h1 class="chapter-title">#{chapter_title}</h1>
          <hr class="chapter-rule" />
          #{body}
        </body>
        </html>
        CONTENT
      end

      def chapter_html_body(chapter, book:, chapter_key:, export_request_id: nil)
        body = chapter_body_html(chapter)
        if book
          body = EpubDataUriImages.extract!(
            body,
            book: book,
            chapter_key: chapter_key,
            export_request_id: export_request_id
          )
        end
        format_content(body, chapter:)
      end

      def title(chapter)
        chapter.display_title_no_volume || chapter.title.presence
      end

      private

      def chapter_body_html(chapter)
        # Read stored HTML directly; Action Text rendering can timeout on huge inline images.
        EpubChapterBodies.raw_html(chapter)
      end

      def css
        @css ||= Rails.root.join('app/assets/stylesheets/epub_content.css').read
      end

      # EPUB chapter XHTML must use proper empty elements: <hr />, <br />, <img ... /> — not <hr></hr> or <img></img>.
      # Inline font/size/color/spacing are stripped here; the stored HTML is not rewritten.
      def format_content(content, chapter: nil)
        html = prepare_chapter_html(content, chapter:)
        return html if html.bytesize >= LARGE_CONTENT_BYTES

        html = normalize_void_tag(html, 'hr')
        html = normalize_void_tag(html, 'br')
        normalize_img_tag(html)
      end

      def prepare_chapter_html(content, chapter:)
        html = UserContent::ExplanationNotes.call(content.to_s)
        html = EpubFootnotes.call(html)
        html = EpubHtmlCleaner.call(html)
        html = EpubMediaPlaceholders.call(html, chapter_url: EpubChapterUrl.call(chapter))
        html = EpubInlineStyles.call(html)
        html = html.gsub('</hr>', '').gsub('</br>', '').gsub('</HR>', '').gsub('</BR>', '')
        html.gsub('&nbsp;', '&#160;').gsub('&NBSP;', '&#160;')
      end

      def normalize_void_tag(html, tag)
        html.gsub(/<#{tag}\b([^>]*)>/i) do
          inner = Regexp.last_match(1).strip.sub(%r{/\s*\z}, '').strip
          inner.empty? ? "<#{tag} />" : "<#{tag} #{inner} />"
        end
      end

      def normalize_img_tag(html)
        html.gsub(/<img\b([^>]*?)>/i) do
          attrs = Regexp.last_match(1).strip
          next '<img />' if attrs.empty?
          next "<img #{attrs}>" if attrs.match?(%r{/\s*\z})

          "<img #{attrs} />"
        end
      end
    end
  end
end
