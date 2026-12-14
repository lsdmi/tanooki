# frozen_string_literal: true

# A reader's idea for the site, paid for with one feature request credit. The credit is spent on create and returned
# once if the team declines the idea (see FeatureRequests::UpdateStatus).
class CreateFeatureRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :feature_requests do |t|
      t.references :user, null: false, foreign_key: true
      t.references :buymeacoffee_event, null: true, foreign_key: true
      t.string :title, null: false, limit: 120
      t.text :description, null: false, limit: 2000
      t.string :status, null: false, default: 'submitted'
      t.text :admin_note
      t.datetime :decided_at
      t.timestamps
    end
  end
end
