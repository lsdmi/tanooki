# frozen_string_literal: true

module Fictions
  # Per-browser showcase offset. Kept in the session so «Інший твір» never puts a query param in the URL.
  class ShowcaseCursor
    INDEX_KEY = :fiction_showcase_index
    GENRE_KEY = :genre_showcase_indexes

    def self.index(session)
      session[INDEX_KEY].to_i
    end

    def self.advance_index!(session, pool_size)
      session[INDEX_KEY] = next_offset(index(session), pool_size)
    end

    def self.retreat_index!(session, pool_size)
      session[INDEX_KEY] = prev_offset(index(session), pool_size)
    end

    def self.genre_index(session, genre_id)
      genre_indexes(session)[genre_id.to_s].to_i
    end

    def self.advance_genre!(session, genre_id, pool_size)
      indexes = genre_indexes(session)
      indexes[genre_id.to_s] = next_offset(genre_index(session, genre_id), pool_size)
      session[GENRE_KEY] = indexes
    end

    def self.retreat_genre!(session, genre_id, pool_size)
      indexes = genre_indexes(session)
      indexes[genre_id.to_s] = prev_offset(genre_index(session, genre_id), pool_size)
      session[GENRE_KEY] = indexes
    end

    def self.next_offset(index, pool_size)
      size = pool_size.to_i
      return 0 if size < 2

      (index.to_i + 1) % size
    end

    def self.prev_offset(index, pool_size)
      size = pool_size.to_i
      return 0 if size < 2

      (index.to_i - 1) % size
    end

    def self.genre_indexes(session)
      raw = session[GENRE_KEY]
      raw.is_a?(Hash) ? raw.stringify_keys : {}
    end
    private_class_method :genre_indexes
  end
end
