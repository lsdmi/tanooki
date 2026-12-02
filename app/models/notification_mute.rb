# frozen_string_literal: true

# A reader silences new-chapter notifications for one fiction. Fan-out skips muted readers for that fiction.
class NotificationMute < ApplicationRecord
  belongs_to :user
  belongs_to :fiction

  validates :fiction_id, uniqueness: { scope: :user_id }
end
