# frozen_string_literal: true

# Current hit-factory season and its ordered fiction slots for the catalog showcase.
class CreateShowcaseSeasons < ActiveRecord::Migration[8.1]
  def change
    create_table :showcase_seasons do |t|
      t.string :name, null: false
      t.boolean :current, null: false, default: false
      t.timestamps
    end
    add_index :showcase_seasons, :current

    create_table :showcase_season_entries do |t|
      t.references :showcase_season, null: false, foreign_key: true
      t.references :fiction, null: false, foreign_key: true
      t.integer :position, null: false
      t.timestamps
    end
    add_index :showcase_season_entries, %i[showcase_season_id position],
              unique: true, name: 'index_showcase_season_entries_on_season_and_position'
    add_index :showcase_season_entries, %i[showcase_season_id fiction_id],
              unique: true, name: 'index_showcase_season_entries_on_season_and_fiction'
  end
end
