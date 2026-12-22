# frozen_string_literal: true

module Adsense
  # Google AdSense units for the chapter reader (in-content slots and drawer overlay; via ChaptersController).
  module ChapterReaderHelper
    DRAWER_MAX_SLOTS = 6

    def adsense_client_id
      Adsense::CLIENT
    end

    # Full-screen drawer overlay (separate slots; auto-open uses Reading::AdDrawerSession).
    def chapter_reader_ad_drawer_live?
      adsense_allowed? && Adsense::DRAWER_SLOTS.any?
    end

    def chapter_reader_ad_drawer_slots
      slots = Adsense::DRAWER_SLOTS
      return [] if slots.empty?

      Array.new(DRAWER_MAX_SLOTS) { |i| slots[i % slots.length] }
    end
  end
end
