# frozen_string_literal: true

# Translation method on the fiction+team pair. NULL = unspecified. Unique pair matches production (no duplicates).
class AddAiAssistToFictionScanlators < ActiveRecord::Migration[8.1]
  def change
    add_column :fiction_scanlators, :ai_assist, :string, after: :scanlator_id
    add_index :fiction_scanlators, %i[fiction_id scanlator_id],
              unique: true,
              name: 'index_fiction_scanlators_on_fiction_id_and_scanlator_id'
  end
end
