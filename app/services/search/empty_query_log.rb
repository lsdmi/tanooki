# frozen_string_literal: true

module Search
  # Counts searches that returned nothing, per day. Logging must never break a search, so errors are only logged.
  class EmptyQueryLog
    MAX_LENGTH = 120

    def self.record(query, on: Date.current)
      new(query, on:).record
    end

    def initialize(query, on:)
      @query = query.to_s.squish.downcase.truncate(MAX_LENGTH, omission: '')
      @on = on
    end

    def record
      return if @query.blank?

      SearchEmptyQuery.connection.execute(upsert_sql)
    rescue ActiveRecord::ActiveRecordError => e
      Rails.logger.warn("[search] empty query log failed: #{e.class}: #{e.message}")
    end

    private

    # One atomic statement: the first empty search of the day inserts the row, every next one increments it.
    def upsert_sql
      now = Time.current
      SearchEmptyQuery.sanitize_sql_array([<<~SQL.squish, @on, @query, now, now])
        INSERT INTO search_empty_queries (day, query, count, created_at, updated_at)
        VALUES (?, ?, 1, ?, ?) AS new
        ON DUPLICATE KEY UPDATE count = search_empty_queries.count + 1, updated_at = new.updated_at
      SQL
    end
  end
end
