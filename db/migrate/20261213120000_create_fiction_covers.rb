# frozen_string_literal: true

# Additional cover art for a fiction (volume covers or standalone art without a volume).
# Primary cover stays on `Fiction#cover`; `volume_number` is nullable so multiple
# standalone covers can coexist under the unique `(fiction_id, volume_number)` index in MySQL.
class CreateFictionCovers < ActiveRecord::Migration[8.1]
  def change
    create_table :fiction_covers, charset: 'utf8mb4', collation: 'utf8mb4_0900_ai_ci' do |t|
      t.references :fiction, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.decimal :volume_number, precision: 9, scale: 1
      t.string :caption, limit: 80
      t.integer :position, null: false, default: 0
      t.timestamps

      t.index %i[fiction_id volume_number], unique: true, name: 'index_fiction_covers_on_fiction_and_volume'
    end
  end
end
