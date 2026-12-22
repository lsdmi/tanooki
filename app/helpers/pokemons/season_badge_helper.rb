# frozen_string_literal: true

module Pokemons
  # Profile copy for a closed season. Place decides the deed; the season is named by its circle, not its number.
  module SeasonBadgeHelper
    CIRCLES = {
      1 => 'winter', 2 => 'winter',
      3 => 'spring', 4 => 'spring',
      5 => 'sun', 6 => 'sun',
      7 => 'summer', 8 => 'summer',
      9 => 'autumn', 10 => 'autumn',
      11 => 'frost', 12 => 'frost'
    }.freeze

    def season_victory_badge(result)
      season = result.pokemon_season
      circle = t("pokemons.seasons.circles.#{CIRCLES.fetch(season.starts_on.month)}")
      t("pokemons.seasons.badges.#{season_badge_key(result)}", circle:, year: season.starts_on.strftime('%y'))
    end

    private

    def season_badge_key(result)
      return :champion if result.place == 1
      return :podium if result.place <= 3
      return :ten if result.place <= 10

      :fighter
    end
  end
end
