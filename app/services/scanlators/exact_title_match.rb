# frozen_string_literal: true

module Scanlators
  # Live teams whose normalized title equals the title being created or renamed.
  # Soft-deleted rows are already hidden by the default scope. `except` is the
  # team currently being edited, so keeping its own name is not a collision.
  class ExactTitleMatch
    def initialize(title:, except: nil)
      @needle = NormalizeTitle.call(title)
      @except_id = except&.id
    end

    def call
      ids = ranked_match_ids
      return [] if ids.empty?

      loaded = Scanlator.with_attached_avatar.where(id: ids).index_by(&:id)
      ids.filter_map { |id| loaded[id] }
    end

    private

    attr_reader :needle, :except_id

    def ranked_match_ids
      return [] if needle.blank?

      rows = matching_rows
      counts = ReleasedChapterCounts.for(rows.map(&:first))
      rows.sort_by { |id, _title| [-counts.fetch(id, 0), id] }.map(&:first)
    end

    def matching_rows
      Scanlator.pluck(:id, :title).select do |id, title|
        id != except_id && NormalizeTitle.call(title) == needle
      end
    end
  end
end
