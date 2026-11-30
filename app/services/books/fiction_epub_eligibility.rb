# frozen_string_literal: true

module Books
  # The one rule for "this fiction can be downloaded as a single EPUB". The button and the download action both
  # ask it, so they cannot disagree.
  #
  # The chapter list is the public one (no viewer): the file is shared by every reader, so it must not carry
  # chapters only a team member can see. Limits are the largest build the heavy worker has already survived on
  # production (docs/backlog/EPUB_FULL_FICTION_SPIKE.md); raise them only after a measured run.
  class FictionEpubEligibility
    MAX_BYTES = 10.megabytes
    MAX_CHAPTERS = 370
    # Set EPUB_FICTION_DISABLED=true on the app to hide the button, refuse new builds and stop serving shared files
    # without a deploy, e.g. when the worker starts restarting.
    KILL_SWITCH_ENV = 'EPUB_FICTION_DISABLED'

    def self.disabled?
      ActiveModel::Type::Boolean.new.cast(ENV.fetch(KILL_SWITCH_ENV, nil)) == true
    end

    attr_reader :fiction

    # One answer per fiction and request: the Chapters tab and the About card both ask on the same page.
    def self.for(fiction)
      Library::RequestMemo.remember(:fiction_epub_eligibility, fiction.id) { new(fiction) }
    end

    def initialize(fiction)
      @fiction = fiction
    end

    def eligible?
      reason.nil?
    end

    # nil when eligible, otherwise why not: :disabled, :licensed, :not_finished, :no_chapters, :duplicates,
    # :too_many_chapters, :too_large or :forbidden. :no_chapters also covers chapters that have no text.
    def reason
      return @reason if defined?(@reason)

      @reason = find_reason
    end

    def chapters
      @chapters ||= Library::ChapterCatalog.listed_chapters_with_scanlators(fiction, viewer: nil)
    end

    def rich_text_ids
      @rich_text_ids ||= ActionText::RichText
                         .where(record_type: 'Chapter', name: 'content', record_id: chapters.map(&:id)).pluck(:id)
    end

    # Identifies this version of the fiction's text; see EpubExportRequest.shared_fingerprint.
    def fingerprint
      EpubExportRequest.shared_fingerprint(fiction:, rich_text_ids:, chapters:)
    end

    def source_bytes
      chapters.sum(&:body_bytes)
    end

    private

    def find_reason
      return :disabled if self.class.disabled?
      return :licensed if fiction.licensed?
      return :not_finished unless fiction.listing_state == :finished
      return :no_chapters if chapters.empty?

      size_or_content_reason
    end

    def size_or_content_reason
      return :duplicates if Library::ChapterNavigation.unique_chapters(chapters).size != chapters.size
      return :too_many_chapters if chapters.size > MAX_CHAPTERS
      return :too_large if source_bytes > MAX_BYTES
      return :no_chapters if rich_text_ids.empty?

      :forbidden unless Books::EpubDownloadPermission.allowed?(chapters)
    end
  end
end
