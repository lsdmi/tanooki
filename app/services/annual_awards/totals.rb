# frozen_string_literal: true

module AnnualAwards
  # Headline counts for the year, without any names. Each count goes through the same visibility rules as the awards.
  class Totals
    Result = Data.define(:chapters_count, :new_fictions_count, :thanks_count, :reviews_count)

    def initialize(period:, now: Time.current)
      @period = period
      @now = now
    end

    def call
      Result.new(
        chapters_count: ChapterDate.published_in(@period, now: @now).where(fiction_id: fiction_ids).count,
        new_fictions_count: NewFictions.new(period: @period).call.count,
        thanks_count: thanks_count,
        reviews_count: FictionReview.where(created_at: @period.range, fiction_id: fiction_ids).count
      )
    end

    private

    def fiction_ids
      @fiction_ids ||= VisibleFictions.relation.select(:id)
    end

    def thanks_count
      ChapterThank.where(created_at: @period.range)
                  .joins(:chapter)
                  .where(chapters: { fiction_id: fiction_ids, deleted_at: nil })
                  .count
    end
  end
end
