# frozen_string_literal: true

module Fictions
  # Ranked genre chips for the fictions index: latest chapter activity.
  class IndexGenreSpotlight
    def self.call(filter: ContentFilters::Preference.open)
      new(filter).call
    end

    def self.warm!
      cached_payload
    end

    def self.cache_key
      [
        'fiction_index/genre_spotlight',
        'chips_v1',
        IndexVariablesManager::GENRE_SPOTLIGHT_INDEX_CARDS
      ]
    end

    def self.cached_payload
      Rails.cache.fetch(cache_key, expires_in: IndexVariablesManager::GENRE_SPOTLIGHT_CACHE_EXPIRY) do
        payload_from_db
      end
    end

    def self.payload_from_db
      new.send(:ranked_genre_ids)
    end

    def initialize(filter = ContentFilters::Preference.open)
      @filter = filter
    end

    def call
      genre_ids = self.class.cached_payload
      return [] if genre_ids.blank?

      visible = visible_genre_ids(genre_ids)
      genres_by_id = Genre.where(id: visible).index_by(&:id)
      genre_ids.filter_map { |id| genres_by_id[id] }.first(IndexVariablesManager::GENRE_SPOTLIGHT_INDEX_CARDS)
    end

    private

    def ranked_genre_ids
      excluded = Genre.where(slug: [Genre::ORIGINAL_SLUG, Genre::FANFICTION_SLUG]).pluck(:id)

      scope = Genre.joins(fictions: :chapters).merge(Chapter.released)
      scope = scope.where.not(id: excluded) if excluded.any?

      scope.group('genres.id')
           .order(Arel.sql("MAX(#{Chapter::PUBLIC_TIME_SQL}) DESC"))
           .limit(IndexVariablesManager.pool_size)
           .pluck('genres.id')
    end

    def visible_genre_ids(genre_ids)
      scope = Fiction.joins(:fiction_genres).where(fiction_genres: { genre_id: genre_ids })
      @filter.apply(scope).distinct.pluck('fiction_genres.genre_id')
    end
  end
end
