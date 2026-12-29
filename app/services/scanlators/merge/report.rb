# frozen_string_literal: true

module Scanlators
  class Merge
    # Row counts printed by the merge task.
    class Report
      def initialize
        @lines = []
      end

      def skipped(label, moved:, skipped:)
        @lines << "#{label} moved #{moved} skipped #{skipped}"
      end

      def fields(names)
        @lines << "fields #{names.presence&.join(' ') || 'none'}"
      end

      def conflict(message)
        @lines << "conflict #{message}"
      end

      def already_merged
        'already merged'
      end

      def to_s
        @lines.join("\n")
      end
    end
  end
end
