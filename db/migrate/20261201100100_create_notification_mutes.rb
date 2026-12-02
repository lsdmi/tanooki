# frozen_string_literal: true

# A reader silences new-chapter notifications for one fiction. Checked by fan-out before inserting rows.
class CreateNotificationMutes < ActiveRecord::Migration[8.1]
  def change
    create_table :notification_mutes do |t|
      t.references :user, null: false, foreign_key: true, index: false
      t.references :fiction, null: false, foreign_key: true
      t.datetime :created_at, null: false

      t.index %i[user_id fiction_id], unique: true
    end
  end
end
