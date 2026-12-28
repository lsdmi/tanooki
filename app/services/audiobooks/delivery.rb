# frozen_string_literal: true

module Audiobooks
  # Whether a stored chapter file may leave the server. Who may listen is ListenAccess.
  # Text edits after ready do not hide the file.
  class Delivery
    def self.available?(chapter)
      return false unless playable_chapter?(chapter)

      audio = chapter.chapter_audio
      audio&.ready? && audio.file.attached?
    end

    def self.playable_chapter?(chapter)
      fiction = chapter&.fiction
      return false if missing?(chapter, fiction)
      return false if chapter.draft? || chapter.scheduled?
      return false if fiction.licensed? || chapter.license_hidden?

      true
    end
    private_class_method :playable_chapter?

    def self.missing?(chapter, fiction)
      chapter.blank? || chapter.deleted? || fiction.blank? || fiction.deleted? || fiction.merged_into_id.present?
    end
    private_class_method :missing?
  end
end
