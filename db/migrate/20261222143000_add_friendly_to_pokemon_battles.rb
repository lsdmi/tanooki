# frozen_string_literal: true

# Profile challenges are unranked and distinct from a 24-hour rematch, so history can name them
# and the daily challenge cap can count only these rows.
class AddFriendlyToPokemonBattles < ActiveRecord::Migration[8.1]
  def change
    add_column :pokemon_battles, :friendly, :boolean, null: false, default: false, after: :ranked
  end
end
