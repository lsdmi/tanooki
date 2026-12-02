# frozen_string_literal: true

# Global notifications switch per reader, and the fan-out marker on chapters (set once a chapter's notifications
# have been created; nil means "not yet notified").
class AddNotificationColumns < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :notifications_enabled, :boolean, null: false, default: true,
                                                         after: :adult_content_acknowledged_at
    add_column :chapters, :notified_at, :datetime, after: :published_at
  end
end
