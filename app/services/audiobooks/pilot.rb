# frozen_string_literal: true

module Audiobooks
  # Wave 1 work. Next unfinished volume chapter is shown after paid requests.
  # The pilot is a fixed fiction id, not the current most_reads rank.
  # Local stale copies of the pilot may still be unvolumed; those stay visible until volume rows exist.
  class Pilot
    FICTION_ID = 567

    def self.fiction
      Fiction.find_by(id: ENV.fetch('AUDIOBOOKS_PILOT_FICTION_ID', FICTION_ID))
    end

    def self.next_chapter
      next_unready(fiction)
    end

    def self.next_unready(fiction)
      return if fiction.blank?

      chapters_for(fiction).detect { |chapter| ChapterEligibility.skip_reason(chapter).nil? && !ready?(chapter) }
    end

    def self.ready?(chapter)
      chapter.chapter_audio&.ready?
    end

    def self.chapters_for(fiction)
      released = fiction.chapters.released.includes(:chapter_audio, :fiction)
      volumed = released.where('volume_number IS NOT NULL AND volume_number > 0')
      scope = volumed.exists? ? volumed : released
      scope.order(:volume_number, :number, :id)
    end
  end
end
