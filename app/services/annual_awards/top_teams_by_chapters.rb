# frozen_string_literal: true

module AnnualAwards
  # Teams ranked by distinct published chapters in the period. A chapter with two teams counts for both.
  # Ties go to the lower scanlator id, so the order is stable.
  class TopTeamsByChapters
    LIMIT = 5
    Entry = Data.define(:scanlator, :chapters_count)

    def initialize(period:, now: Time.current, limit: LIMIT)
      @period = period
      @now = now
      @limit = limit
    end

    def call
      scanlators = Scanlator.where(id: counts.keys).index_by(&:id)
      counts.filter_map { |id, count| Entry.new(scanlators[id], count) if scanlators[id] }
            .sort_by { |entry| [-entry.chapters_count, entry.scanlator.id] }
            .first(@limit)
    end

    private

    def counts
      @counts ||= ChapterScanlator.where(chapter_id: chapter_ids)
                                  .group(:scanlator_id).distinct.count(:chapter_id)
    end

    def chapter_ids
      ChapterDate.published_in(@period, now: @now)
                 .where(fiction_id: VisibleFictions.relation.select(:id))
                 .select(:id)
    end
  end
end
