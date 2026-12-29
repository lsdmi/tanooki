# frozen_string_literal: true

# Soft-deleted teams keep their old slug and point here so the address can 301 to the team that survived a merge.
class AddMergeColumnsToScanlators < ActiveRecord::Migration[8.1]
  def change
    change_table :scanlators, bulk: true do |t|
      t.datetime :deleted_at
      t.index :deleted_at
      t.references :merged_into, null: true, foreign_key: { to_table: :scanlators, on_delete: :nullify }
    end
  end
end
