# frozen_string_literal: true

# feature_request_credits: unspent ideas a reader can submit. buymeacoffee_tier: the active BuyMeACoffee membership tier
# (supporter, patron) or nil. Credits are not capped; a cancelled membership keeps the credits already granted.
class AddBuymeacoffeeFieldsToUsers < ActiveRecord::Migration[8.1]
  def change
    change_table :users, bulk: true do |t|
      t.integer :feature_request_credits, null: false, default: 0
      t.string :buymeacoffee_tier
    end
  end
end
