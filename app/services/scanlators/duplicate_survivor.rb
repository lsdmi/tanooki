# frozen_string_literal: true

module Scanlators
  # The team a duplicate group should keep: more released chapters, then more members, then the smaller id.
  # A clean slug does not outrank those counts. The admin list still points out when another card holds it.
  class DuplicateSurvivor
    def self.call(rows)
      rows.max_by { |row| [row.chapters, row.members, -row.id] }.scanlator
    end

    def self.clean_slug_elsewhere?(rows, survivor)
      survivor_row = rows.find { |row| row.id == survivor.id }
      survivor_row&.uuid? && rows.any? { |row| !row.uuid? }
    end
  end
end
