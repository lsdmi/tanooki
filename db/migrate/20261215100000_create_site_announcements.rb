# frozen_string_literal: true

# Broadcast news from the site (home strip). Dismiss remembered per user or guest cookie.
class CreateSiteAnnouncements < ActiveRecord::Migration[8.1]
  def change
    create_announcements
    create_dismissals
  end

  private

  def create_announcements
    create_table :site_announcements do |t|
      t.string :slug, null: false
      t.string :title, null: false
      t.string :body
      t.string :cta_label, null: false
      t.string :cta_path, null: false
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.integer :priority, null: false, default: 0
      t.string :audience, null: false, default: 'everyone'
      t.timestamps
    end
    add_index :site_announcements, :slug, unique: true
    add_index :site_announcements, %i[starts_at ends_at priority]
  end

  def create_dismissals
    create_table :site_announcement_dismissals do |t|
      t.references :user, null: false, foreign_key: true
      t.references :site_announcement, null: false, foreign_key: true
      t.timestamps
    end
    add_index :site_announcement_dismissals, %i[user_id site_announcement_id],
              unique: true, name: 'index_site_announcement_dismissals_uniqueness'
  end
end
