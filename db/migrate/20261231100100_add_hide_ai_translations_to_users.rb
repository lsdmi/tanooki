# frozen_string_literal: true

# Reader opt-in to hide AI-assisted translations from discovery lists. Off until the account turns it on.
class AddHideAiTranslationsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :hide_ai_translations, :boolean, null: false, default: false, after: :notifications_enabled
  end
end
