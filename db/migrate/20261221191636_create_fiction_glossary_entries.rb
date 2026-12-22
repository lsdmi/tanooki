# frozen_string_literal: true

# Per-fiction translation glossary: source term → canonical Ukrainian + optional note.
class CreateFictionGlossaryEntries < ActiveRecord::Migration[8.1]
  def change
    create_table :fiction_glossary_entries, charset: 'utf8mb4', collation: 'utf8mb4_general_ci' do |t|
      t.references :fiction, null: false, foreign_key: { on_delete: :cascade }
      t.string :source, null: false, limit: 120
      t.string :canonical, null: false, limit: 120
      t.string :note, limit: 240
      t.timestamps null: false
    end

    add_index :fiction_glossary_entries, %i[fiction_id source],
              unique: true,
              name: 'index_fiction_glossary_entries_on_fiction_and_source'
  end
end
