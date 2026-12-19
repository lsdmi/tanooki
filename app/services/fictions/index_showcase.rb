# frozen_string_literal: true

module Fictions
  # Homepage / genre showcase: cache sampled fiction ids, then load rows with cover, genres, and ratings.
  # Licensed works never get a slide: the showcase promotes reading here, and the cached ids can outlive a
  # license, so the load filters again.
  class IndexShowcase
    CACHE_KEY = 'fiction_showcase_ids/fresh_for_promo_v5'
    INDEX_CACHE_EXPIRY = 1.hour
    GENRE_CACHE_EXPIRY = 12.hours
    POOL_LIMIT = 24
    SAMPLE_SIZE = POOL_LIMIT + 8

    def self.for_index(filter: ContentFilters::Preference.open)
      load_cached(CACHE_KEY, INDEX_CACHE_EXPIRY, filter) { random_sample_index }
    end

    def self.for_genre(genre, filter: ContentFilters::Preference.open)
      key = ['fiction_showcase_genre', 'fresh_for_promo_v5', genre.id]
      load_cached(key, GENRE_CACHE_EXPIRY, filter) { random_sample_for_genre(genre) }
    end

    def self.pick(records, index)
      pool = Array(records)
      return [] if pool.empty?

      [pool[index.to_i % pool.size]]
    end

    class << self
      private

      def id_pool
        (
          IndexVariablesManager.latest_updates_ids_for_badges.to_a +
          IndexVariablesManager.most_reads_ids_for_badges.to_a +
          IndexVariablesManager.popular_novelty_ids_for_badges.to_a
        ).uniq
      end

      def random_sample_index
        Fiction
          .not_licensed
          .fresh_for_promo
          .where(id: id_pool)
          .where.not(short_description: [nil, ''])
          .joins(:cover_attachment)
          .distinct
          .pluck(:id)
          .sample(SAMPLE_SIZE)
      end

      def random_sample_for_genre(genre)
        Fiction
          .not_licensed
          .fresh_for_promo
          .where(id: id_pool)
          .where.not(short_description: [nil, ''])
          .joins(:genres, :cover_attachment)
          .where(genres: { id: genre.id })
          .distinct
          .pluck(:id)
          .sample(SAMPLE_SIZE)
      end

      def load_cached(key, expiry, filter, &)
        ids = Rails.cache.fetch(key, expires_in: expiry, &)
        records = load_fictions(ids, filter)
        return records if records.any? || ids.blank?

        Rails.cache.delete(key)
        ids = Rails.cache.fetch(key, expires_in: expiry, &)
        load_fictions(ids, filter)
      end

      def load_fictions(ids, filter)
        return Fiction.none if ids.blank?

        filter.apply(
          Fiction.not_licensed
                 .fresh_for_promo
                 .where(id: ids)
                 .joins(:cover_attachment)
                 .includes(:fiction_ratings, :cover_attachment, :banner_attachment, :genres)
                 .in_order_of(:id, ids)
        ).limit(POOL_LIMIT)
      end
    end
  end
end
