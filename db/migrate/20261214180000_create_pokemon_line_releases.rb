# frozen_string_literal: true

class CreatePokemonLineReleases < ActiveRecord::Migration[8.1]
  def change
    create_table :pokemon_line_releases, charset: 'utf8mb4', collation: 'utf8mb4_0900_ai_ci' do |t|
      t.references :user, null: false, foreign_key: { on_delete: :cascade }
      t.bigint :line_root_id, null: false
      t.references :pokemon_season, null: false, foreign_key: { on_delete: :cascade }
      t.integer :candies, null: false, default: 0
      t.datetime :created_at, null: false

      t.index %i[user_id line_root_id pokemon_season_id],
              unique: true, name: 'index_pokemon_line_releases_on_user_line_season'
    end

    add_foreign_key :pokemon_line_releases, :pokemons, column: :line_root_id, on_delete: :cascade
  end
end
