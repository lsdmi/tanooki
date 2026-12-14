# frozen_string_literal: true

module Pokemons
  # Hidden GA4 markers for pokemon_analytics.js (same idea as search_analytics).
  module AnalyticsHelper
    def pokemon_analytics_markers(events)
      return if events.blank?

      safe_join(events.map { |item| pokemon_analytics_marker(item) })
    end

    def pokemon_analytics_marker(item)
      tag.div(
        hidden: true,
        data: {
          pokemon_analytics_event: item.fetch('event'),
          pokemon_analytics_params: item.fetch('params', {}).to_json
        }
      )
    end
  end
end
