# frozen_string_literal: true

module About
  # Public scale numbers for /about. Cached so the page never runs the counts on every request.
  class PlatformStats
    CACHE_KEY = 'about/platform_stats/v1'
    CACHE_TTL = 1.hour

    def self.call
      Rails.cache.fetch(CACHE_KEY, expires_in: CACHE_TTL) do
        {
          fictions: Fiction.count,
          chapters: Chapter.released.count,
          teams: Scanlator.count
        }
      end
    end
  end
end
