# frozen_string_literal: true

# Home announcements stay visible for the campaign window. The dismiss control is gone,
# so stored dismissals no longer change what the strip shows.
class DropSiteAnnouncementDismissals < ActiveRecord::Migration[8.1]
  def up
    drop_table :site_announcement_dismissals, if_exists: true
  end

  def down
    create_table :site_announcement_dismissals, charset: 'utf8mb4', collation: 'utf8mb4_general_ci' do |t|
      t.bigint :user_id, null: false
      t.bigint :site_announcement_id, null: false
      t.timestamps null: false
      t.index :site_announcement_id, name: 'index_site_announcement_dismissals_on_site_announcement_id'
      t.index %i[user_id site_announcement_id], unique: true, name: 'index_site_announcement_dismissals_uniqueness'
      t.index :user_id, name: 'index_site_announcement_dismissals_on_user_id'
    end
    add_foreign_key :site_announcement_dismissals, :site_announcements
    add_foreign_key :site_announcement_dismissals, :users
  end
end
