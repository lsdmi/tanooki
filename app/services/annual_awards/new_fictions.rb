# frozen_string_literal: true

module AnnualAwards
  # Fictions created in the period. `top` is the list shown on the page: the fictions among them with the most active
  # subscriptions in the period, so a new fiction with no readers is not listed.
  class NewFictions
    SAMPLE = 5
    Result = Data.define(:count, :top)

    def initialize(period:)
      @period = period
    end

    def call
      Result.new(
        count: VisibleFictions.relation.where(created_at: @period.range).count,
        top: TopFictionsByActiveSubscriptions.new(period: @period, limit: SAMPLE, created_in: @period.range).call
      )
    end
  end
end
