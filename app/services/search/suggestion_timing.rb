# frozen_string_literal: true

module Search
  # TEMPORARY (p95 investigation for /search/suggestions). Wraps one suggestions request and logs
  # how its server time splits between OpenSearch, SQL, and everything else. Logs only the query
  # length, never the query text. Remove once the p95 is settled.
  class SuggestionTiming
    LOG_TAG = '[suggest-timing]'

    def self.measure(query:, &)
      new(query:).measure(&)
    end

    def initialize(query:)
      @query = query.to_s
    end

    def measure(&)
      totals = { opensearch_ms: 0.0, sql_ms: 0.0, sql_count: 0 }
      owner = Thread.current
      started = monotonic_ms

      result = ActiveSupport::Notifications.subscribed(opensearch_callback(totals, owner), 'search.searchkick') do
        ActiveSupport::Notifications.subscribed(sql_callback(totals, owner), 'sql.active_record', &)
      end

      log(totals, total_ms: monotonic_ms - started)
      result
    end

    private

    attr_reader :query

    def opensearch_callback(totals, owner)
      lambda do |_name, start, finish, _id, _payload|
        return unless Thread.current == owner

        totals[:opensearch_ms] += (finish - start) * 1000
      end
    end

    def sql_callback(totals, owner)
      lambda do |_name, start, finish, _id, payload|
        return unless Thread.current == owner
        return if payload[:name] == 'SCHEMA' || payload[:cached]

        totals[:sql_ms] += (finish - start) * 1000
        totals[:sql_count] += 1
      end
    end

    def log(totals, total_ms:)
      Rails.logger.info(
        format(
          '%<tag>s query_length=%<length>d total_ms=%<total>.0f ' \
          'opensearch_ms=%<os>.0f sql_ms=%<sql>.0f sql_count=%<count>d',
          tag: LOG_TAG, length: query.length, total: total_ms, os: totals[:opensearch_ms],
          sql: totals[:sql_ms], count: totals[:sql_count]
        )
      )
    end

    def monotonic_ms
      Process.clock_gettime(Process::CLOCK_MONOTONIC) * 1000
    end
  end
end
