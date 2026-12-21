# frozen_string_literal: true

module Layout
  # Seasonal chrome: a light winter field and snow on browse pages, never in the chapter reader.
  module NewYearHelper
    SEASON_START_MONTH = 12
    SEASON_START_DAY = 15
    SEASON_END_MONTH = 1
    SEASON_END_DAY = 14

    def new_year_atmosphere?
      new_year_season? && !immersive_reader_layout?
    end

    def new_year_season?(today = Time.zone.today)
      after_season_start?(today) || before_season_end?(today)
    end

    private

    def after_season_start?(today)
      today.month == SEASON_START_MONTH && today.day >= SEASON_START_DAY
    end

    def before_season_end?(today)
      today.month == SEASON_END_MONTH && today.day <= SEASON_END_DAY
    end
  end
end
