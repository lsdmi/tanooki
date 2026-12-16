# frozen_string_literal: true

module Books
  # Adds cover art (optional), title page, HTML contents, and end-matter colophon.
  module EpubCoverSpine
    module_function

    def add_cover!(book, chapter, volume_title:)
      cover_href = attach_cover_image!(book, chapter)
      add_cover_image_page!(book, chapter, cover_href) if cover_href
      add_titlepage!(book, chapter, volume_title:, cover_href:)
    end

    def add_contents!(book, chapters:, chapter_hrefs:, volume_hrefs: {})
      html = EpubContentsPage.generate(chapters:, chapter_hrefs:, volume_hrefs:)
      item = book.add_item('text/contents.xhtml', content: StringIO.new(html))
      item.landmark(type: 'toc', title: I18n.t('books.epub.toc_title'))
    end

    def add_colophon!(book, chapter, version_date:)
      html = EpubColophonPage.generate(chapter, version_date:)
      item = book.add_item('text/colophon.xhtml', content: StringIO.new(html))
      item.landmark(type: 'colophon', title: I18n.t('books.epub_cover.colophon_title'))
    end

    def attach_cover_image!(book, chapter)
      attachment = EpubCoverAttachment.smallest_for(chapter.fiction)
      binary, extension = EpubDataUriImageOptimizer.optimize_attachment(attachment)
      return nil if binary.blank?

      href = "images/cover.#{extension}"
      EpubManifestOnly.add!(book, href, content: StringIO.new(binary)).cover_image
      "../#{href}"
    rescue ActiveStorage::FileNotFoundError, ActiveStorage::IntegrityError
      nil
    end

    def add_cover_image_page!(book, chapter, cover_href)
      html = EpubCoverImagePage.generate(chapter, cover_href:)
      item = book.add_item('text/cover-image.xhtml', content: StringIO.new(html))
      item.landmark(type: 'cover', title: I18n.t('books.epub.cover'))
      EpubManifestOnly.set_linear!(book, item, 'no')
    end

    def add_titlepage!(book, chapter, volume_title:, cover_href:)
      html = EpubCoverPage.generate(chapter, volume_title)
      item = book.add_item('text/cover.xhtml', content: StringIO.new(html))
      landmark_titlepage!(item, cover_href)
    end

    def landmark_titlepage!(item, cover_href)
      if cover_href
        item.landmark(type: 'titlepage', title: I18n.t('books.epub.titlepage'))
      else
        item.landmark(type: 'cover', title: I18n.t('books.epub.cover'))
      end
    end
  end
end
