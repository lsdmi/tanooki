# frozen_string_literal: true

# Banner kicker type: news / hit / holiday.
class AddKindToSiteAnnouncements < ActiveRecord::Migration[8.1]
  def change
    add_column :site_announcements, :kind, :string, null: false, default: 'news', after: :slug
  end
end
