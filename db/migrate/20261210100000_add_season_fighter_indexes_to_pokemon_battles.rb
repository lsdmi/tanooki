# frozen_string_literal: true

# Dex recent_scope (Pokemons::DexLeaderboard.recent_scope) lists the trainers who fought in a season, as attacker or
# defender. The season-only index cannot answer that per trainer, so each lookup scanned every battle of the season.
class AddSeasonFighterIndexesToPokemonBattles < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def up
    add_online_index :pokemon_battles, %i[pokemon_season_id attacker_id],
                     name: 'index_pokemon_battles_on_season_and_attacker'
    add_online_index :pokemon_battles, %i[pokemon_season_id defender_id],
                     name: 'index_pokemon_battles_on_season_and_defender'
  end

  def down
    remove_online_index :pokemon_battles, 'index_pokemon_battles_on_season_and_defender'
    remove_online_index :pokemon_battles, 'index_pokemon_battles_on_season_and_attacker'
  end

  private

  def add_online_index(table, columns, name:)
    return if index_exists?(table, columns, name: name)

    column_list = Array(columns).map { |column| quote_column_name(column) }.join(', ')

    execute <<~SQL.squish
      ALTER TABLE #{quote_table_name(table)}
      ADD INDEX #{quote_column_name(name)} (#{column_list}),
      ALGORITHM=INPLACE, LOCK=NONE
    SQL
  end

  def remove_online_index(table, name)
    return unless index_exists?(table, name: name)

    execute <<~SQL.squish
      ALTER TABLE #{quote_table_name(table)}
      DROP INDEX #{quote_column_name(name)},
      ALGORITHM=INPLACE, LOCK=NONE
    SQL
  end
end
