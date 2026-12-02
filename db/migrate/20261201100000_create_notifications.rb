# frozen_string_literal: true

# Reader notifications, one row per (reader, chapter, kind). Fan-out (Phase 2) inserts them idempotently through the
# unique index added in AddIndexesToNotifications.
class CreateNotifications < ActiveRecord::Migration[8.1]
  def change
    create_table :notifications do |t|
      t.references :user, null: false, foreign_key: true
      t.references :fiction, null: false, foreign_key: true
      t.references :chapter, null: false, foreign_key: true
      t.integer :kind, null: false, default: 0
      t.integer :source, null: false, default: 0
      t.datetime :read_at
      t.datetime :created_at, null: false
    end
  end
end
