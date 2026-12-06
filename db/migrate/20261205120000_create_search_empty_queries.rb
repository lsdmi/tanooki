# frozen_string_literal: true

# Daily count of searches that returned nothing. Stores only the normalized text: no user, no IP.
class CreateSearchEmptyQueries < ActiveRecord::Migration[8.1]
  def change
    create_table :search_empty_queries do |t|
      t.date :day, null: false
      t.string :query, null: false, limit: 120
      t.integer :count, null: false, default: 0
      t.timestamps
    end

    add_index :search_empty_queries, %i[day query], unique: true
  end
end
