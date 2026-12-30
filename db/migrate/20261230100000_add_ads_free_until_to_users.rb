# frozen_string_literal: true

# Paid ads-free pass end time. Membership still hides ads via buymeacoffee_tier while it is active.
class AddAdsFreeUntilToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :ads_free_until, :datetime, after: :buymeacoffee_tier
  end
end
