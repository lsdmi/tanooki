# frozen_string_literal: true

require 'test_helper'

module Pokemons
  class SeasonBadgeHelperTest < ActionView::TestCase
    include SeasonBadgeHelper

    test 'a podium finish names the season circle' do
      season = PokemonSeason.new(starts_on: Date.new(2026, 5, 1))
      result = SeasonResult.new(pokemon_season: season, place: 3, percentile: 0.8)

      assert_equal "П'єдестал кола сонця · 26", season_victory_badge(result)
    end

    test 'first place is the champion of that circle' do
      season = PokemonSeason.new(starts_on: Date.new(2026, 9, 1))
      result = SeasonResult.new(pokemon_season: season, place: 1, percentile: 0.99)

      assert_equal 'Чемпіон осіннього кола · 26', season_victory_badge(result)
    end
  end
end
