# frozen_string_literal: true

# Raid badges remember how much of the bar that trainer took, so the profile copy can follow the deed.
class AddTierToPokemonRaidBadges < ActiveRecord::Migration[8.1]
  def up
    add_column :pokemon_raid_badges, :tier, :string, null: false, default: 'join'
    backfill_tiers
  end

  def down
    remove_column :pokemon_raid_badges, :tier
  end

  private

  def backfill_tiers
    PokemonRaidBadge.includes(:pokemon_raid).find_each do |badge|
      damage = badge.pokemon_raid.raid_attacks.where(user_id: badge.user_id).sum(:damage)
      badge.update_columns(tier: Pokemons::Raids::Reward.for(badge.pokemon_raid, damage).key.to_s)
    end
  end
end
