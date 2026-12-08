# frozen_string_literal: true

module AnnualAwards
  # The data behind /awards/:year, or nil when there is no page (the controller answers 404).
  # A closed year is served from its snapshot, and the first request after the year closes takes it, so the page
  # works even if the January job did not run. An open year has no page yet.
  class Page
    def self.call(year:, now: Time.current)
      number = Integer(year, exception: false)
      return unless number && Period.valid_year?(number, now:)
      return unless Period.new(year: number).closed?(now:)

      Snapshot.take!(year: number, now:).payload
    end
  end
end
