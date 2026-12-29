# frozen_string_literal: true

module Scanlators
  # One title key for lookup, the create/update check, and duplicate groups.
  # Lowercase; letters and digits only, same rule as Fictions::DuplicateGroups.normalize.
  module NormalizeTitle
    def self.call(value)
      value.to_s.downcase.gsub(/[^\p{L}\p{Nd}]/, '')
    end
  end
end
