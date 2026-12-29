# frozen_string_literal: true

module Scanlators
  # Released chapter counts for a handful of teams, keyed by scanlator id.
  module ReleasedChapterCounts
    def self.for(ids)
      ids = Array(ids)
      return {} if ids.empty?

      Chapter.released.joins(:scanlators).where(scanlators: { id: ids }).group('scanlators.id').count
    end
  end
end
