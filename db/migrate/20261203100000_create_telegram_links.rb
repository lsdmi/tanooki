# frozen_string_literal: true

# One row per reader for the personal Telegram bot. Pending: token_digest set, chat_id nil. Active: chat_id set,
# revoked_at nil. Revoked: revoked_at set, chat_id and token cleared. last_notification_id is the newest notification
# already announced to the chat (or present when it was linked), so a digest never repeats and never sends history.
class CreateTelegramLinks < ActiveRecord::Migration[8.1]
  def change
    create_table :telegram_links do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.bigint :chat_id, index: { unique: true }
      t.string :token_digest, index: { unique: true }
      t.datetime :token_expires_at, :linked_at, :revoked_at
      t.bigint :last_notification_id, null: false, default: 0
      t.timestamps
    end
  end
end
