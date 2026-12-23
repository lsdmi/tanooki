# frozen_string_literal: true

# Set when the team has a public @username and @BakaInUaBot can post in that channel.
class AddTelegramReadyAtToScanlators < ActiveRecord::Migration[8.1]
  def change
    add_column :scanlators, :telegram_ready_at, :datetime
  end
end
