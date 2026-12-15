# frozen_string_literal: true

module SiteAnnouncements
  # Dismissible home strip for one SiteAnnouncement. Low visual weight; one CTA.
  class BannerComponent < ViewComponent::Base
    def initialize(announcement:)
      super()
      @announcement = announcement
    end

    private

    attr_reader :announcement

    def banner_dom_id
      helpers.dom_id(announcement, :banner)
    end
  end
end
