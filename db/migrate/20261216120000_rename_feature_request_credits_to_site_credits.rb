# frozen_string_literal: true

# Universal Baka credits (PB-54): rename the ideas-only balance column.
class RenameFeatureRequestCreditsToSiteCredits < ActiveRecord::Migration[8.0]
  def change
    rename_column :users, :feature_request_credits, :site_credits
  end
end
