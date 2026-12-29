# frozen_string_literal: true

module Scanlators
  # Top title matches for the new-team form. Hundreds of teams, so SQL/pluck is enough.
  class TitleLookup
    LIMIT = 5
    MIN_LENGTH = 2

    def initialize(query)
      @query = query.to_s.strip
      @needle = NormalizeTitle.call(@query)
    end

    def call
      return [] if query.length < MIN_LENGTH || needle.blank?

      ids = ranked_match_ids
      return [] if ids.empty?

      loaded = Scanlator.with_attached_avatar.where(id: ids).index_by(&:id)
      ids.filter_map { |id| loaded[id] }
    end

    private

    attr_reader :query, :needle

    def ranked_match_ids
      rows = matching_rows
      counts = ReleasedChapterCounts.for(rows.map(&:first))
      rows.sort_by { |id, title| rank(title, counts.fetch(id, 0), id) }.first(LIMIT).map(&:first)
    end

    def matching_rows
      Scanlator.pluck(:id, :title).select do |_id, title|
        NormalizeTitle.call(title).include?(needle)
      end
    end

    def rank(title, chapters, id)
      exact = NormalizeTitle.call(title) == needle ? 0 : 1
      [exact, -chapters, id]
    end
  end
end
