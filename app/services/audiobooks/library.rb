# frozen_string_literal: true

module Audiobooks
  # Ready chapter files grouped by fiction for the public audio page.
  class Library
    def self.ready_chapters
      chapters = ChapterAudio.ready.includes(:file_attachment, chapter: :fiction).filter_map do |audio|
        chapter = audio.chapter
        chapter if chapter && Delivery.available?(chapter)
      end
      preload_library_chapters(chapters)
    end

    def self.grouped
      grouped = ready_chapters.group_by(&:fiction).transform_values do |chapters|
        chapters.sort_by { |chapter| [chapter.volume_number.to_i, chapter.number.to_f, chapter.id] }
      end
      grouped.sort_by { |fiction, _chapters| fiction.title.to_s }
    end

    def self.preload_library_chapters(chapters)
      return chapters if chapters.empty?

      ActiveRecord::Associations::Preloader.new(
        records: chapters,
        associations: [:chapter_audio, { fiction: { cover_attachment: :blob } }]
      ).call
      chapters
    end
    private_class_method :preload_library_chapters
  end
end
