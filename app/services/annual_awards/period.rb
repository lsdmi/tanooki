# frozen_string_literal: true

module AnnualAwards
  # One calendar year in the site's zone. Ranges are half-open: `start_at` is in, `end_at` is out.
  class Period
    ZONE = 'Europe/Kyiv'
    # Earliest year with reader activity in the data (chapters and reading progress start in 2023).
    FIRST_YEAR = 2023

    attr_reader :year

    def self.valid_year?(year, now: Time.current)
      year.is_a?(Integer) && year.between?(FIRST_YEAR, now.in_time_zone(ZONE).year)
    end

    def self.closed_years(now: Time.current)
      (FIRST_YEAR...now.in_time_zone(ZONE).year).to_a.reverse
    end

    def initialize(year:)
      @year = Integer(year)
    end

    def start_at
      zone.local(year, 1, 1)
    end

    def end_at
      zone.local(year + 1, 1, 1)
    end

    def range
      start_at...end_at
    end

    def closed?(now: Time.current)
      end_at <= now
    end

    private

    def zone
      Time.find_zone!(ZONE)
    end
  end
end
