# frozen_string_literal: true

module Books
  # Builds a temporary EPUB file from chapter +ActionText::RichText+ ids (optional volume title for naming).
  # fiction_version_at marks a whole-fiction build: the file is named after the fiction and its cover carries the
  # fiction title and this date as the version.
  class EpubExport
    attr_reader :file_path, :filename

    def initialize(rich_text_ids, volume_title = nil, export_request_id: nil, fiction_version_at: nil)
      @rich_text_ids = Array(rich_text_ids).map(&:to_i)
      @volume_title = volume_title
      @export_request_id = export_request_id
      @fiction_version_at = fiction_version_at
      suffix = export_request_id || SecureRandom.hex(8)
      @file_path = Rails.root.join('tmp', "epub_export_#{suffix}.epub").to_s
    end

    def generate
      book = Books::EpubBuilder.new(
        @rich_text_ids, @volume_title, export_request_id: @export_request_id, fiction_version_at: @fiction_version_at
      ).build
      record_progress('packaging')
      book.generate_epub(@file_path)
      set_filename
      self
    end

    private

    def set_filename
      @filename = filename_for(chapters_scope.load)
    end

    def filename_for(chapters)
      first = chapters.first
      return "#{first.fiction_title}.epub" if @fiction_version_at
      return "#{first.fiction_title}. #{Books::EpubChapterHtml.title(first)}.epub" if chapters.size == 1

      "#{[first.fiction_title, @volume_title].compact_blank.join(' ')}.epub"
    end

    def chapters_scope
      Books::EpubBuilder.chapters_scope(@rich_text_ids)
    end

    def record_progress(step)
      EpubExportProgress.update!(@export_request_id, step)
    end
  end
end
