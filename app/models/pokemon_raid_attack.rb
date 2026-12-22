# frozen_string_literal: true

# One trainer's strike on the weekly boss. Teams, seed and events stay stored with the damage.
class PokemonRaidAttack < ApplicationRecord
  self.table_name = 'raid_attacks'

  belongs_to :pokemon_raid
  belongs_to :user
end
