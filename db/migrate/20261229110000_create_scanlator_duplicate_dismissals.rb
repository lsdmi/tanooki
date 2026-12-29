# frozen_string_literal: true

# Pairs an admin marked as different teams, so the duplicate list does not offer them again.
class CreateScanlatorDuplicateDismissals < ActiveRecord::Migration[8.1]
  def change
    create_table :scanlator_duplicate_dismissals do |t|
      t.references :scanlator, null: false, foreign_key: { on_delete: :cascade }
      t.references :other_scanlator, null: false, foreign_key: { to_table: :scanlators, on_delete: :cascade }
      t.references :user, foreign_key: { on_delete: :nullify }
      t.timestamps
    end

    add_index :scanlator_duplicate_dismissals, %i[scanlator_id other_scanlator_id],
              unique: true, name: 'index_scanlator_duplicate_dismissals_on_pair'
    add_check_constraint :scanlator_duplicate_dismissals, 'scanlator_id < other_scanlator_id',
                         name: 'scanlator_duplicate_dismissals_ordered_pair'
  end
end
