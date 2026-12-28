# frozen_string_literal: true

module Audiobooks
  # Hard-delete cleanup. Soft delete and drafts keep the file; delivery already hides it.
  class PurgeChapter
    def self.call(chapter)
      new(chapter).call
    end

    def initialize(chapter)
      @chapter = chapter
    end

    def call
      audio = ChapterAudio.find_by(chapter_id: @chapter.id)
      return if audio.blank?

      audio.file.purge if audio.file.attached?
      audio.destroy!
    end
  end
end
