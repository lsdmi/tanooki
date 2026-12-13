# frozen_string_literal: true

module Attachments
  # Reads image width/height from Active Storage analyze metadata, with cached FastImage fallback.
  class ImageDimensions
    MISSING_DIMENSIONS = :missing

    def self.from_blob(blob)
      new(blob).dimensions
    end

    def initialize(blob)
      @blob = blob
    end

    def dimensions
      from_metadata || from_fast_image
    end

    private

    attr_reader :blob

    def from_metadata
      metadata = blob.metadata
      width = metadata['width']
      height = metadata['height']
      return unless width.to_i.positive? && height.to_i.positive?

      [width.to_i, height.to_i]
    rescue StandardError
      nil
    end

    def from_fast_image
      cached = Rails.cache.fetch(cache_key, expires_in: 1.day) do
        read_fast_image || MISSING_DIMENSIONS
      end
      cached == MISSING_DIMENSIONS ? nil : cached
    rescue StandardError
      nil
    end

    def read_fast_image
      blob.open { |file| FastImage.size(file.path) }
    rescue StandardError
      nil
    end

    def cache_key
      ['attachments/image_dimensions/v1', blob.id, blob.checksum]
    end
  end
end
