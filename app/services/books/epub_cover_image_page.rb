# frozen_string_literal: true

module Books
  # Image-only cover XHTML: one full-bleed figure for the shelf and landmarks.
  class EpubCoverImagePage
    def self.generate(chapter, cover_href:)
      new(chapter, cover_href:).generate
    end

    def initialize(chapter, cover_href:)
      @chapter = chapter
      @cover_href = cover_href
    end

    def generate
      title = ERB::Util.html_escape(@chapter.fiction_title)
      <<~HTML
        <!DOCTYPE html>
        <html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops">
        <head><title>#{title}</title><style>#{styles}</style></head>
        <body class="epub-cover-image"><img src="#{@cover_href}" alt="#{title}"/></body>
        </html>
      HTML
    end

    private

    def styles
      <<~CSS
        .epub-cover-image {
          margin: 0;
          padding: 0;
          text-align: center;
          background: transparent;
        }
        .epub-cover-image img {
          display: block;
          width: 100%;
          max-width: 100%;
          height: auto;
          margin: 0;
          border: 0;
        }
      CSS
    end
  end
end
