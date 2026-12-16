# frozen_string_literal: true

module Books
  # Renders the text title page for an EPUB (cover art lives on EpubCoverImagePage).
  class EpubCoverPage
    def self.generate(chapter, volume_title = nil)
      new(chapter, volume_title).generate
    end

    def initialize(chapter, volume_title = nil)
      @chapter = chapter
      @volume_title = volume_title
    end

    def generate
      <<-HTML
      <!DOCTYPE html>
      <html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops">
      <head>
        <title>#{title}</title>
        <style>
          #{cover_styles}
        </style>
      </head>
      <body class="epub-cover">
        #{cover_content}
      </body>
      </html>
      HTML
    end

    private

    attr_reader :chapter, :volume_title

    def title
      volume_title || chapter.title
    end

    def cover_styles
      EpubFrontMatterCss.read
    end

    def cover_content
      EpubCoverContent.new(chapter, volume_title:).build
    end
  end
end
