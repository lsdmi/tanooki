# frozen_string_literal: true

# One pair of scanlator teams an admin decided are not the same group.
# The smaller id is always `scanlator_id`, so a pair is stored once.
class ScanlatorDuplicateDismissal < ApplicationRecord
  belongs_to :scanlator, inverse_of: false
  belongs_to :other_scanlator, class_name: 'Scanlator', inverse_of: false
  belongs_to :user, optional: true

  validates :user, presence: true, on: :create
  validate :ordered_ids

  def self.dismiss(scanlators, user:)
    ids = scanlators.map(&:id).uniq.sort
    ids.combination(2) { |left, right| remember(left, right, user) }
  end

  def self.pairs
    pluck(:scanlator_id, :other_scanlator_id).to_set
  end

  def self.remember(left, right, user)
    find_or_create_by!(scanlator_id: left, other_scanlator_id: right) { |row| row.user = user }
  end
  private_class_method :remember

  private

  def ordered_ids
    return if scanlator_id.present? && other_scanlator_id.present? && scanlator_id < other_scanlator_id

    errors.add(:other_scanlator_id, :invalid)
  end
end
