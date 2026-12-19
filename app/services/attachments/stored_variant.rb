# frozen_string_literal: true

module Attachments
  # Finds an already stored Active Storage variant for a blob.
  # Development reads production objects and must not write new variants, so callers
  # can still serve a matching file that production already generated.
  class StoredVariant
    def self.image(blob, transformations)
      cache = RecordCache.images
      key = [blob.id, transformations]
      return cache[key] if cache.key?(key)

      cache[key] = new(blob, transformations).image
    end

    def initialize(blob, transformations)
      @blob = blob
      @transformations = transformations
    end

    def image
      record = matching_record || nearest_record
      record.image if record&.image&.attached?
    end

    private

    attr_reader :blob, :transformations

    def matching_record
      records.find { |record| equivalent_digests.include?(record.variation_digest) }
    end

    def nearest_record
      target = requested_width
      return if target.zero?

      candidates = records.select { |record| stored_format?(record) }
      candidates.min_by { |record| (stored_width(record) - target).abs }
    end

    def requested_width
      Array(transformations.deep_symbolize_keys[:resize_to_limit]).first.to_i
    end

    def stored_format?(record)
      return false unless record.image.attached?

      format = transformations.deep_symbolize_keys[:format].to_s
      record.image.content_type == "image/#{format}"
    end

    def stored_width(record)
      record.image.blob.metadata['width'].to_i
    end

    def records
      RecordCache.records[blob.id] ||= blob.variant_records.includes(image_attachment: :blob).to_a
    end

    def equivalent_digests
      equivalent_transformations.map { |candidate| ActiveStorage::Variation.wrap(candidate).digest }.uniq
    end

    def equivalent_transformations
      base = transformations.deep_symbolize_keys
      format_values(base[:format]).flat_map do |format|
        candidate = format ? base.merge(format:) : base
        [candidate, format_first(candidate)]
      end
    end

    def format_values(format)
      return [nil] if format.nil?

      text = format.to_s
      [format, text, text.encode(Encoding::UTF_8), format.to_sym]
    end

    def format_first(candidate)
      return candidate unless candidate.key?(:format)

      { format: candidate[:format] }.merge(candidate.except(:format))
    end

    # Per-request cache so a catalog page does not reload the same variant rows for every cover tag.
    class RecordCache < ActiveSupport::CurrentAttributes
      attribute :records, :images

      def records
        super || (self.records = {})
      end

      def images
        super || (self.images = {})
      end
    end
  end
end
