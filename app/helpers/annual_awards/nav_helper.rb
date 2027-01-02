# frozen_string_literal: true

module AnnualAwards
  # Sitewide link to «Підсумки року»: the latest closed year, once one exists.
  module NavHelper
    def latest_annual_awards_year(now: Time.current)
      Period.closed_years(now:).first
    end
  end
end
