# frozen_string_literal: true

module Root
  # Card copy for the home page «Нові релізи» rail.
  module RecentlyUpdatedHelper
    def recently_updated_cards(fictions, latest_chapters_by_fiction)
      fictions.filter_map do |fiction|
        chapter = latest_chapters_by_fiction[fiction.id]
        next unless chapter

        { fiction: fiction, chapter: chapter }
      end
    end
  end
end
