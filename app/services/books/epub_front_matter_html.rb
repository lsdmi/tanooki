# frozen_string_literal: true

module Books
  # Shared XHTML shell for title page, contents, volume breaks, and colophon.
  module EpubFrontMatterHtml
    module_function

    def document(title:, body_class:, inner:, epub_type: nil)
      type_attr = epub_type ? %( epub:type="#{epub_type}") : ''
      "#{head(title)}<body class=\"epub-cover #{body_class}\"#{type_attr}>\n#{inner}\n</body>\n</html>\n"
    end

    def heading(title_html)
      <<~HTML.strip
        <p class="kicker">#{I18n.t('books.epub_cover.kicker')}</p>
        <hr class="rule" />
        <h1 class="title">#{title_html}</h1>
      HTML
    end

    def head(title)
      <<~HTML
        <!DOCTYPE html>
        <html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops">
        <head>
          <title>#{ERB::Util.html_escape(title)}</title>
          <style>
            #{EpubFrontMatterCss.read}
          </style>
        </head>
      HTML
    end
  end
end
