# frozen_string_literal: true

# A reader's personal Telegram chat for the daily new-chapter digest. The state machine lives in
# TelegramNotifications::Linking; this model only names the states.
class TelegramLink < ApplicationRecord
  belongs_to :user

  scope :active, -> { where.not(chat_id: nil).where(revoked_at: nil) }

  # Looked up by id on purpose: user.telegram_link on a user that was also loaded in a list makes Bullet flag an N+1.
  def self.of(user)
    find_by(user_id: user.id)
  end

  def active?
    chat_id.present? && revoked_at.nil?
  end
end
