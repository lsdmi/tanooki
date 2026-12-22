# frozen_string_literal: true

# Additional cover art attached to a fiction (volume cover or standalone art).
class FictionCover < ApplicationRecord
  MAX_STANDALONE_PER_FICTION = 8
  MAX_CAPTION_LENGTH = 80

  belongs_to :fiction, touch: true
  has_one_attached :image, service: Rails.configuration.x.public_images.service

  # Volumes that have at least one chapter (0 means "no volume" on chapters).
  def self.chapter_volume_numbers(fiction)
    fiction.chapters.where.not(volume_number: [nil, 0]).distinct.order(:volume_number).pluck(:volume_number)
  end

  # Volumes a new cover can still take: a volume has at most one cover.
  def self.free_volume_numbers(fiction)
    taken = fiction.covers.where.not(volume_number: nil).pluck(:volume_number)
    chapter_volume_numbers(fiction) - taken
  end

  def self.format_volume_number(number)
    return if number.nil?

    number == number.to_i ? number.to_i.to_s : number.to_f.to_s
  end

  def formatted_volume_number
    self.class.format_volume_number(volume_number)
  end

  before_validation :normalize_attributes

  validate :image_attached
  validates :caption, length: { maximum: MAX_CAPTION_LENGTH }, allow_nil: true
  validates :volume_number, numericality: { greater_than: 0 }, allow_nil: true
  validates :volume_number, uniqueness: { scope: :fiction_id }, allow_nil: true

  validate :image_format
  validate :volume_exists_in_fiction_chapters, if: -> { volume_number.present? && fiction.present? }
  validate :covers_limit_per_fiction, on: :create, if: -> { fiction.present? && volume_number.nil? }

  private

  def normalize_attributes
    self.volume_number = nil if volume_number.blank? || volume_number.zero?
    self.caption = caption.to_s.squish.presence
  end

  def image_attached
    return if image.attached?

    errors.add(:base, 'Оберіть файл обкладинки.')
  end

  def image_format
    return unless image.attached?
    return if attachment_changes['image'].blank?
    return if image.content_type.in?(CoverImageValidator::ALLOWED_CONTENT_TYPES)

    errors.add(:image, 'має бути WebP, AVIF, JPEG або PNG.')
  end

  def volume_exists_in_fiction_chapters
    return if fiction.chapters.exists?(volume_number: volume_number)

    errors.add(:volume_number, 'немає серед розділів твору.')
  end

  def covers_limit_per_fiction
    return if fiction.covers.where(volume_number: nil).count < MAX_STANDALONE_PER_FICTION

    errors.add(:base, "Можна додати не більше #{MAX_STANDALONE_PER_FICTION} обкладинок без тому.")
  end
end
