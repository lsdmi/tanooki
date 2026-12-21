# frozen_string_literal: true

module Fictions
  # Catalog showcase pool: current-season hits that have both a banner and lettering.
  # Licensed works and content-filter exclusions drop out on load, because cached ids can outlive either.
  class IndexShowcase
    CACHE_KEY = 'fiction_showcase_ids/season_kit_v1'
    KIT_STAMP_KEY = 'fiction_showcase_kit/stamp'
    INDEX_CACHE_EXPIRY = 1.hour
    POOL_LIMIT = ShowcaseSeason::SLOT_COUNT

    def self.for_index(filter: ContentFilters::Preference.open)
      load_cached(filter)
    end

    def self.cache_fingerprint
      [Rails.cache.read(CACHE_KEY), Rails.cache.read(KIT_STAMP_KEY)]
    end

    def self.bust_cache!
      Rails.cache.delete(CACHE_KEY)
      Rails.cache.write(KIT_STAMP_KEY, SecureRandom.hex(8))
    end

    def self.pick(records, index)
      pool = Array(records)
      return [] if pool.empty?

      [pool[index.to_i % pool.size]]
    end

    class << self
      private

      def season_kit_ids
        season = ShowcaseSeason.current_season
        return [] unless season

        season.entries.includes(fiction: %i[banner_attachment lettering_attachment]).filter_map do |entry|
          entry.fiction_id if entry.ready?
        end
      end

      def load_cached(filter)
        ids = Rails.cache.fetch(CACHE_KEY, expires_in: INDEX_CACHE_EXPIRY) { season_kit_ids }
        records = load_fictions(ids, filter)
        return records if records.any? || ids.blank?

        Rails.cache.delete(CACHE_KEY)
        ids = Rails.cache.fetch(CACHE_KEY, expires_in: INDEX_CACHE_EXPIRY) { season_kit_ids }
        load_fictions(ids, filter)
      end

      def load_fictions(ids, filter)
        return Fiction.none if ids.blank?

        filter.apply(
          Fiction.not_licensed
                 .where(id: ids)
                 .joins(:banner_attachment, :lettering_attachment)
                 .includes(:banner_attachment, :lettering_attachment)
                 .in_order_of(:id, ids)
        ).limit(POOL_LIMIT)
      end
    end
  end
end
