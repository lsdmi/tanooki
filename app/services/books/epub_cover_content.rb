# frozen_string_literal: true

module Books
  # Builds inner HTML for an EPUB title page (text only — cover art is a separate spine item).
  class EpubCoverContent
    def initialize(chapter, volume_title: nil)
      @chapter = chapter
      @volume_title = volume_title
    end

    def build
      (heading_block + [meta_tag, source_tag]).join("\n")
    end

    private

    def heading_block
      [
        %(<p class="kicker">#{I18n.t('books.epub_cover.kicker')}</p>),
        '<hr class="rule" />',
        %(<h1 class="title">#{@chapter.fiction_title}</h1>),
        subtitle_tag
      ]
    end

    # Volume / section line. Whole-fiction covers keep only the fiction title.
    def subtitle_tag
      return '' if chapter_title.blank? || chapter_title == @chapter.fiction_title

      %(<p class="subtitle">#{chapter_title}</p>)
    end

    def meta_tag
      parts = [@chapter.author.presence, translators.presence].compact
      return '' if parts.empty?

      %(<p class="meta">#{parts.join(%(<span class="meta-sep"> · </span>))}</p>)
    end

    def source_tag
      href = ERB::Util.html_escape("#{EpubOrigin::HOST}/fictions/#{@chapter.fiction_slug}")
      label = ERB::Util.html_escape(I18n.t('books.epub_cover.source_label'))
      %(<p class="source"><a href="#{href}">#{label}</a></p>)
    end

    def chapter_title
      @volume_title || @chapter.title.presence || @chapter.display_title
    end

    def translators
      @chapter.scanlators.map(&:title).to_sentence
    end
  end
end
