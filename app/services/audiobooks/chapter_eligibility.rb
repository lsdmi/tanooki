# frozen_string_literal: true

module Audiobooks
  # Why a chapter cannot enter the voice-over queue. nil means it can.
  class ChapterEligibility
    def self.skip_reason(chapter)
      new(chapter).skip_reason
    end

    def initialize(chapter)
      @chapter = chapter
    end

    def skip_reason
      return :missing if missing_record?
      return :draft if @chapter.draft?
      return :scheduled if @chapter.scheduled?
      return :licensed if licensed?
      return :empty if NarrationText.call(@chapter).blank?

      nil
    end

    private

    def missing_record?
      fiction = @chapter&.fiction
      @chapter.blank? || @chapter.deleted? || fiction.blank? || fiction.deleted? || fiction.merged_into_id.present?
    end

    def licensed?
      @chapter.license_hidden? || @chapter.fiction.licensed?
    end
  end
end
