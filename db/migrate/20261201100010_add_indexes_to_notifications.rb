# frozen_string_literal: true

# The unique index makes a repeated fan-out a no-op. The inbox and the nav badge read through the
# (user_id, read_at, created_at) index.
class AddIndexesToNotifications < ActiveRecord::Migration[8.1]
  def change
    change_table :notifications, bulk: true do |t|
      t.index %i[user_id chapter_id kind], unique: true
      t.index %i[user_id read_at created_at]
      t.index %i[user_id fiction_id]
    end
  end
end
