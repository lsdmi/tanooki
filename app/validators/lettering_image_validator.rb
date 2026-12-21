# frozen_string_literal: true

# Validates showcase lettering: transparent WebP or PNG whose height fits the strip.
class LetteringImageValidator
  ALLOWED_CONTENT_TYPES = %w[image/webp image/png].freeze
  MAX_HEIGHT = 330

  attr_reader :file, :errors

  def initialize(file)
    @file = file
    @errors = []
  end

  def valid?
    return true if file.blank?

    validate_format
    dimensions = extract_dimensions
    validate_height(dimensions[1]) if dimensions
    validate_transparency if errors.empty?

    errors.empty?
  end

  private

  def validate_format
    return if file.content_type.in?(ALLOWED_CONTENT_TYPES)

    errors << 'Напис має бути прозорим WebP або PNG.'
  end

  def extract_dimensions
    FastImage.size(file.tempfile.path).tap do |dims|
      errors << 'Не вдалося визначити розміри напису.' unless dims
    end
  end

  def validate_height(height)
    return if height <= MAX_HEIGHT

    errors << "Висота напису має бути не більшою за #{MAX_HEIGHT}px."
  end

  def validate_transparency
    image = Vips::Image.new_from_file(file.tempfile.path)
    return if image.has_alpha? && image.extract_band(image.bands - 1).min < 255

    errors << 'Напис має бути прозорим WebP або PNG.'
  rescue Vips::Error
    errors << 'Не вдалося прочитати напис.'
  end
end
