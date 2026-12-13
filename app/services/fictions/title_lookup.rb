# frozen_string_literal: true

module Fictions
  # Top title matches for the new-fiction form. Delegates to Fictions::Search;
  # a dead search index returns no suggestions instead of an error.
  class TitleLookup
    LIMIT = 5
    FIELDS = Fictions::Search::TITLE_FIELDS

    def initialize(query)
      @query = query.to_s.strip
    end

    def call
      Fictions::Search.records(
        query,
        fields: FIELDS,
        limit: LIMIT,
        includes: [:scanlators, { cover_attachment: :blob }]
      ) || []
    end

    private

    attr_reader :query
  end
end
