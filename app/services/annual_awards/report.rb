# frozen_string_literal: true

module AnnualAwards
  # Everything the year page shows, for one year. The same data serves every viewer. The page blurs 18+ covers
  # for viewers who have not acknowledged adult content, so the cache key has no audience in it.
  # Empty sections come back empty, not nil.
  class Report
    Result = Data.define(:period, :closed, :totals, :new_fictions, :team_leaders, :fiction_leaders, :genre_awards)

    def initialize(year:, now: Time.current)
      @period = Period.new(year:)
      @now = now
    end

    def call
      Result.new(
        period: @period,
        closed: @period.closed?(now: @now),
        totals: Totals.new(period: @period, now: @now).call,
        new_fictions: NewFictions.new(period: @period).call,
        team_leaders: TopTeamsByChapters.new(period: @period, now: @now).call,
        fiction_leaders: TopFictionsByActiveSubscriptions.new(period: @period).call,
        genre_awards: GenreLeaders.new(period: @period).call
      )
    end
  end
end
