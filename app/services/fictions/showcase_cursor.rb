# frozen_string_literal: true

module Fictions
  # Per-browser showcase offset. Kept in the session so rotation never puts a query param in the URL.
  class ShowcaseCursor
    INDEX_KEY = :fiction_showcase_index

    def self.index(session)
      session[INDEX_KEY].to_i
    end

    def self.advance_index!(session, pool_size)
      session[INDEX_KEY] = next_offset(index(session), pool_size)
    end

    def self.retreat_index!(session, pool_size)
      session[INDEX_KEY] = prev_offset(index(session), pool_size)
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
  end
end
