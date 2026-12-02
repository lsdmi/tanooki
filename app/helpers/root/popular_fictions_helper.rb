# frozen_string_literal: true

module Root
  # Card fields for the cover strips («Популярне ранобе», фанфіки, similar). Genres are not shown on strip covers.
  module PopularFictionsHelper
    def popular_fiction_card_stats(fiction)
      {
        views: format_view_count(fiction.views),
        rating: formatted_fiction_rating(fiction)
      }
    end

    private

    def formatted_fiction_rating(fiction)
      return '—' unless fiction.average_rating.positive?

      number_with_precision(fiction.average_rating, precision: 1)
    end
  end
end
