# frozen_string_literal: true

# Profile mark for a trainer who hit a legendary raid boss.
# One badge per trainer and species. The tier follows that trainer's damage share.
class PokemonRaidBadge < ApplicationRecord
  TIERS = %w[join hit strike].freeze

  belongs_to :user
  belongs_to :pokemon
  belongs_to :pokemon_raid

  validates :tier, inclusion: { in: TIERS }
end
