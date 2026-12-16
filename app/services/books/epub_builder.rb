# frozen_string_literal: true

module Books
  # Builds a GEPUB book from ordered chapter records.
  class EpubBuilder
    def self.chapters_scope(rich_text_ids)
      chapter_ids = ActionText::RichText.where(id: Array(rich_text_ids), record_type: 'Chapter').select(:record_id)

      Chapter.where(id: chapter_ids).released.ordered_by_volume_and_number
    end

    def initialize(rich_text_ids, volume_title = nil, export_request_id: nil, fiction_version_at: nil)
      @rich_text_ids = Array(rich_text_ids).map(&:to_i)
      @volume_title = volume_title
      @export_request_id = export_request_id
      @fiction_version_at = fiction_version_at
    end

    def build
      chapters = chapters_scope.includes(:fiction, :scanlators).to_a
      book = GEPUB::Book.new
      EpubMetadata.apply!(book, chapters:, volume_title: @volume_title, fiction_version_at: @fiction_version_at)
      finish_book(book, chapters)
    end

    private

    def finish_book(book, chapters)
      chapter_hrefs = chapter_href_map(chapters)
      volume_hrefs = volume_href_map(chapters)
      add_spine(book, chapters, chapter_hrefs, volume_hrefs)
      EpubToc.apply!(book, chapters:, chapter_hrefs:, volume_hrefs:)
      book.generate_nav_doc(I18n.t('books.epub.toc_title'))
      book
    end

    def add_spine(book, chapters, chapter_hrefs, volume_hrefs)
      book.ordered do
        add_front_matter(book, chapters.first)
        record_processing_step('contents')
        EpubCoverSpine.add_contents!(book, chapters:, chapter_hrefs:, volume_hrefs:)
        add_body(book, chapters, chapter_hrefs, volume_hrefs)
        record_processing_step('colophon')
        EpubCoverSpine.add_colophon!(book, chapters.first, version_date:)
      end
    end

    def add_front_matter(book, chapter)
      record_processing_step('cover')
      EpubCoverSpine.add_cover!(book, chapter, volume_title: cover_title(chapter))
    end

    def add_body(book, chapters, chapter_hrefs, volume_hrefs)
      inserted_volumes = {}
      chapters.each_with_index do |chapter, index|
        maybe_add_volume_page!(book, chapter, volume_hrefs, inserted_volumes)
        add_chapter(book, chapter, index, chapters.size, chapter_hrefs.fetch(chapter.id))
      end
    end

    def maybe_add_volume_page!(book, chapter, volume_hrefs, inserted_volumes)
      volume = EpubToc.volume_key(chapter.volume_number)
      return unless volume
      return unless volume_hrefs.key?(volume)
      return if inserted_volumes[volume]

      record_processing_step("volume #{volume}")
      href = volume_hrefs.fetch(volume)
      book.add_item(href, content: StringIO.new(EpubVolumePage.generate(volume)))
      inserted_volumes[volume] = true
    end

    def chapter_href_map(chapters)
      total = chapters.size
      chapters.each_with_index.to_h { |chapter, index| [chapter.id, chapter_href(index, total)] }
    end

    def volume_href_map(chapters)
      return {} unless EpubToc.nested?(chapters)

      EpubToc.normalize_volume_hrefs(
        EpubToc.nonzero_volumes(chapters).index_with { |volume| EpubVolumePage.href(volume) }
      )
    end

    def chapters_scope
      self.class.chapters_scope(@rich_text_ids)
    end

    # A whole-fiction file is titled by the fiction, not by whichever chapter happens to come first.
    def cover_title(chapter)
      return @volume_title if @volume_title
      return chapter.fiction_title if @fiction_version_at

      EpubChapterHtml.title(chapter)
    end

    def version_date
      @fiction_version_at&.in_time_zone&.to_date
    end

    def add_chapter(book, chapter, index, total, href)
      record_processing_step("chapter #{index + 1}/#{total}")
      chapter_key = total == 1 ? 'chapter_1' : "chapter_#{index + 1}"
      html = chapter_html(book, chapter, chapter_key)
      item = book.add_item(href, content: StringIO.new(html))
      # One bodymatter landmark: readers use it as "start reading", not a TOC duplicate.
      item.landmark(type: 'bodymatter', title: EpubChapterHtml.title(chapter)) if index.zero?
      GC.start(full_mark: false)
      href
    end

    def chapter_href(index, total)
      total == 1 ? 'text/content.xhtml' : "text/chapter_#{index + 1}.xhtml"
    end

    def chapter_html(book, chapter, chapter_key)
      EpubChapterHtml.html(chapter, book: book, chapter_key: chapter_key, export_request_id: @export_request_id)
    end

    def record_processing_step(step)
      EpubExportProgress.update!(@export_request_id, step)
    end
  end
end
