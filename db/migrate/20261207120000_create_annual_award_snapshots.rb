# frozen_string_literal: true

# The year-end awards page for a closed year, frozen when the year closes. Stores the whole rendered result,
# so later changes to subscriptions or statuses do not move a published year.
class CreateAnnualAwardSnapshots < ActiveRecord::Migration[8.1]
  def change
    create_table :annual_award_snapshots do |t|
      t.integer :year, null: false
      t.json :payload, null: false
      t.timestamps
    end

    add_index :annual_award_snapshots, :year, unique: true
  end
end
