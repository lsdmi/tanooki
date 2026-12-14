# frozen_string_literal: true

module Fictions
  # Single entry point for fiction text search across the catalog, title lookup, bookshelves, and overlay.
  # Uses OpenSearch via Searchkick with word_start on title/author fields and bounded fuzzy matching.
  class Search
    MIN_QUERY_LENGTH = 2
    DEFAULT_LIMIT = 500
    DEFAULT_FIELDS = [
      { 'title^2' => :word_start },
      { 'alternative_title' => :word_start },
      { 'author' => :word_start },
      { 'english_title' => :word_start },
      'scanlators',
      'tag_names^0.5'
    ].freeze
    TITLE_FIELDS = [
      { 'title^2' => :word_start },
      { 'alternative_title' => :word_start },
      { 'english_title' => :word_start }
    ].freeze
    DEFAULT_MISSPELLINGS = { edit_distance: 1, prefix_length: 2 }.freeze
    # Fuzzy matching on 1–3 character queries matches almost everything and is the slowest OpenSearch path.
    FUZZY_MIN_QUERY_LENGTH = 4
    # Longer words tolerate two typos (e.g. «монолгю» → «монолог»); short ones keep one to avoid noise.
    WIDE_FUZZY_MIN_QUERY_LENGTH = 7
    WIDE_MISSPELLINGS = { edit_distance: 2, prefix_length: 2 }.freeze
    SEARCH_ERRORS = [
      Searchkick::Error,
      Faraday::Error,
      Errno::ECONNREFUSED,
      SocketError,
      Timeout::Error,
      OpenSearch::Transport::Transport::Error
    ].freeze

    def self.ids(query, **)
      new(query, **).ids
    end

    def self.records(query, **)
      new(query, **).records
    end

    def self.hidden_eighteen_matches?(ids, query)
      return like_scope(Fiction.content_rating_eighteen, query).exists? if ids.nil?
      return false if ids.empty?

      Fiction.where(id: ids).content_rating_eighteen.exists?
    end

    def self.like_scope(scope, query)
      like = "%#{ActiveRecord::Base.sanitize_sql_like(query)}%"
      scope.where(
        'fictions.title LIKE :q OR fictions.alternative_title LIKE :q ' \
        'OR fictions.english_title LIKE :q OR fictions.author LIKE :q',
        q: like
      )
    end

    def initialize(query, fields: DEFAULT_FIELDS, limit: DEFAULT_LIMIT, where: nil, includes: nil)
      @query = query.to_s.strip
      @fields = fields
      @limit = limit
      @where = where
      @includes = includes
    end

    # Returns ordered fiction IDs, or nil when OpenSearch is unavailable so callers can fall back to SQL LIKE.
    def ids
      return [] if query.length < MIN_QUERY_LENGTH

      Fiction.search(query, **search_options(load: false)).hits.map { |hit| hit['_id'].to_i }
    rescue *SEARCH_ERRORS => e
      Rails.logger.warn("[fictions] search ids failed: #{e.class}: #{e.message}")
      nil
    end

    # Returns loaded Fiction records, or nil when OpenSearch is unavailable.
    def records
      return [] if query.length < MIN_QUERY_LENGTH

      Fiction.search(query, **search_options(load: true)).to_a
    rescue *SEARCH_ERRORS => e
      Rails.logger.warn("[fictions] search records failed: #{e.class}: #{e.message}")
      nil
    end

    private

    attr_reader :query, :fields, :limit, :where, :includes

    def search_options(load:)
      options = {
        fields: fields,
        limit: limit,
        misspellings: misspellings_for_query,
        where: merged_where,
        load: load
      }
      options[:includes] = includes if load && includes.present?
      options
    end

    def misspellings_for_query
      return false if query.length < FUZZY_MIN_QUERY_LENGTH
      return WIDE_MISSPELLINGS if query.length >= WIDE_FUZZY_MIN_QUERY_LENGTH

      DEFAULT_MISSPELLINGS
    end

    def merged_where
      active = Fiction.searchkick_active_where
      return active if where.blank?

      { _and: [active, where] }
    end
  end
end
