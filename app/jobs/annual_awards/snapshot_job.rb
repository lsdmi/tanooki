# frozen_string_literal: true

module AnnualAwards
  # Yearly, 00:05 on 1 January in Kyiv: freezes the year that just closed. A missed run is caught by the first
  # request to that year's page (AnnualAwards::Page).
  class SnapshotJob < ApplicationJob
    queue_as :default

    def perform
      now = Time.current
      year = now.in_time_zone(Period::ZONE).year - 1
      Snapshot.take!(year:, now:) if Period.new(year:).closed?(now:)
    end
  end
end
