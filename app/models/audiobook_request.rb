# frozen_string_literal: true

# A paid request to voice a fiction. The site stores the request; the owner generates files by hand.
class AudiobookRequest < ApplicationRecord
  STATUSES = %w[pending fulfilled].freeze

  belongs_to :user
  belongs_to :fiction

  enum :status, STATUSES.index_by(&:to_sym), default: :pending, validate: true

  validate :one_pending_per_fiction, if: :pending?

  scope :pending_first, -> { pending.order(:created_at, :id) }

  private

  def one_pending_per_fiction
    duplicate = self.class.pending.where(user_id:, fiction_id:).where.not(id:)
    errors.add(:user_id, :taken) if duplicate.exists?
  end
end
