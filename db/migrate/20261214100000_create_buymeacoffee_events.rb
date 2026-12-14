# frozen_string_literal: true

# One row per BuyMeACoffee webhook event we accepted. external_event_id is the event_id from the envelope, unique, so a
# retried delivery never grants credits twice. user_id is nil until the supporter's email matches a Baka account.
class CreateBuymeacoffeeEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :buymeacoffee_events do |t|
      t.string :external_event_id, null: false, index: { unique: true }
      t.string :event_type, null: false
      t.string :supporter_email
      t.integer :amount_cents, null: false, default: 0
      t.string :currency, null: false, default: ''
      t.references :user, null: true, foreign_key: true
      t.string :status, null: false, default: 'ignored'
      t.json :payload
      t.timestamps
    end
  end
end
