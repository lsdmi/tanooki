# frozen_string_literal: true

# Stored TTS audio for one chapter. Status changes go through the bang methods, not controllers.
class ChapterAudio < ApplicationRecord
  STATUSES = %w[pending ready failed].freeze

  belongs_to :chapter
  has_one_attached :file

  enum :status, STATUSES.index_by(&:to_sym), default: :pending, validate: true

  validates :chapter_id, uniqueness: true
  validates :content_digest, length: { is: 64 }, allow_nil: true
  validates :char_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :duration_seconds, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validate :ready_requires_file_and_digest

  def mark_failed!(message)
    update!(status: :failed, error_message: message.to_s.presence || 'failed')
  end

  # Attach the listened file and freeze the digest of the text that was voiced.
  # Call this only after the owner has listened. Generation writes an outbox MP3 and leaves status pending.
  def mark_ready!(file:, narration_text:, voice:, provider:, duration_seconds:)
    text = narration_text.to_s
    raise ArgumentError, 'narration_text is blank' if text.blank?

    transaction do
      self.file.attach(file)
      update!(ready_attributes(text, voice:, provider:, duration_seconds:))
    end
  end

  private

  def ready_attributes(text, voice:, provider:, duration_seconds:)
    {
      status: :ready,
      voice:,
      provider:,
      content_digest: Audiobooks::ContentDigest.call(text),
      char_count: text.length,
      duration_seconds:,
      error_message: nil,
      generated_at: Time.current
    }
  end

  def ready_requires_file_and_digest
    return unless ready?

    errors.add(:file, :blank) unless file.attached?
    errors.add(:content_digest, :blank) if content_digest.blank?
  end
end
