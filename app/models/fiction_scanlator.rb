# frozen_string_literal: true

# Join model linking fictions to scanlator teams.
class FictionScanlator < ApplicationRecord
  AI_ASSIST_VALUES = %w[none assisted].freeze

  belongs_to :fiction
  belongs_to :scanlator, counter_cache: :fictions_count

  validates :ai_assist, inclusion: { in: AI_ASSIST_VALUES }, allow_nil: true
  validate :original_cannot_be_assisted

  after_commit :invalidate_scanlator_stats_cache, on: %i[create destroy]

  private

  def original_cannot_be_assisted
    return unless ai_assist == 'assisted'
    return unless fiction && AiTranslationMarkers::Pair.original?(fiction)

    errors.add(:ai_assist, :original)
  end

  def invalidate_scanlator_stats_cache
    Scanlators::StatsCacheInvalidation.for_scanlator_ids(scanlator_id)
  end
end
