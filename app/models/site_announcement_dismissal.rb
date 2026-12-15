# frozen_string_literal: true

# A signed-in reader closed a site announcement; guests use a cookie instead.
class SiteAnnouncementDismissal < ApplicationRecord
  belongs_to :user
  belongs_to :site_announcement

  validates :site_announcement_id, uniqueness: { scope: :user_id }
end
