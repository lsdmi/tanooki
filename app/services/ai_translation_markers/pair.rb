# frozen_string_literal: true

module AiTranslationMarkers
  # Reads the translation-method state of one fiction+team pair. Originals never carry a public mark.
  class Pair
    def self.original?(fiction)
      if fiction.association(:genres).loaded?
        fiction.genres.any? { |genre| genre.slug == Genre::ORIGINAL_SLUG }
      else
        fiction.genres.exists?(slug: Genre::ORIGINAL_SLUG)
      end
    end

    def initialize(record)
      @record = record
    end

    def stored
      record.ai_assist
    end

    def unspecified?
      stored.nil?
    end

    def state_key
      stored.presence || 'unspecified'
    end

    def marked?
      return false if self.class.original?(record.fiction)

      stored == 'assisted'
    end

    private

    attr_reader :record
  end
end
