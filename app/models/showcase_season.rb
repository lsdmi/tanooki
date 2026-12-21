# frozen_string_literal: true

# One hit-factory season. The current row is the source of truth for showcase rotation.
class ShowcaseSeason < ApplicationRecord
  SLOT_COUNT = 5

  has_many :entries, -> { order(:position) },
           class_name: 'ShowcaseSeasonEntry', dependent: :destroy, inverse_of: :showcase_season
  has_many :fictions, through: :entries

  validates :name, presence: true, length: { maximum: 40 }

  scope :current, -> { where(current: true) }

  def self.current_season
    current.order(id: :desc).first
  end
end
