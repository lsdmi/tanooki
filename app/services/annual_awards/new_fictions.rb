# frozen_string_literal: true

module AnnualAwards
  # Fictions created in the period, with the newest few for display.
  class NewFictions
    SAMPLE = 5
    Result = Data.define(:count, :latest)

    def initialize(period:)
      @period = period
    end

    def call
      scope = VisibleFictions.relation.where(created_at: @period.range)
      Result.new(count: scope.count, latest: scope.order(created_at: :desc, id: :desc).limit(SAMPLE).to_a)
    end
  end
end
