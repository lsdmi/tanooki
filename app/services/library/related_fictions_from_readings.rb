# frozen_string_literal: true

module Library
  # Builds a deduplicated list of genre-related fictions from the user's reading history.
  class RelatedFictionsFromReadings
    def initialize(readings, limit = 5, exclude_ids: Set.new)
      @readings = readings
      @limit = limit
      @exclude_ids = exclude_ids
    end

    def call
      ids = call_ids
      return [] if ids.empty?

      Fiction.where(id: ids).index_by(&:id).values_at(*ids).compact
    end

    def call_ids
      result = []
      seen = Set.new
      @readings.each do |reading|
        collect_ids(reading, result, seen)
        break if result.size >= @limit
      end
      result
    end

    private

    def collect_ids(reading, result, seen)
      fiction = reading.fiction
      return unless fiction

      Fictions::SimilarFictions.new(fiction).cached_ids.each do |id|
        next if seen.include?(id) || @exclude_ids.include?(id)

        result << id
        seen << id
        break if result.size >= @limit
      end
    end
  end
end
