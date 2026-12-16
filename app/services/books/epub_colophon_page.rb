# frozen_string_literal: true

module Books
  # End-matter: brand, build date, source link, and the full legal notice.
  class EpubColophonPage
    def self.generate(chapter, version_date: nil)
      new(chapter, version_date:).generate
    end

    def initialize(chapter, version_date: nil)
      @chapter = chapter
      @version_date = version_date
    end

    def generate
      title = I18n.t('books.epub_cover.colophon_title')
      EpubFrontMatterHtml.document(
        title:,
        body_class: 'epub-colophon',
        epub_type: 'colophon',
        inner: body(title)
      )
    end

    private

    def body(title)
      [
        EpubFrontMatterHtml.heading(ERB::Util.html_escape(title)),
        version_tag,
        source_tag,
        %(<p class="legal">#{I18n.t('books.epub_cover.disclaimer_full')}</p>)
      ].join("\n")
    end

    def version_tag
      return '' unless @version_date

      date = I18n.l(@version_date, format: '%-d %B %Y')
      %(<p class="version">#{I18n.t('books.epub_cover.version', date:)}</p>)
    end

    def source_tag
      href = ERB::Util.html_escape("#{EpubOrigin::HOST}/fictions/#{@chapter.fiction_slug}")
      label = ERB::Util.html_escape(I18n.t('books.epub_cover.source_label'))
      %(<p class="source"><a href="#{href}">#{label}</a></p>)
    end
  end
end
