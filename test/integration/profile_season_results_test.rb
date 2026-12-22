# frozen_string_literal: true

require 'test_helper'

class ProfileSeasonResultsTest < ActionDispatch::IntegrationTest
  include RaidHelpers

  setup do
    @user = users(:user_one)
    @season = PokemonSeason.create!(number: 50, starts_on: Date.new(2026, 3, 1), ends_on: Date.new(2026, 4, 30),
                                    closed_at: Time.zone.parse('2026-05-01'))
    SeasonResult.create!(pokemon_season: @season, user: @user, place: 2, percentile: 0.8, glicko_rating: 1700,
                         glicko_deviation: 100, glicko_floor: 1500, battles: 5, wins: 3)
  end

  test 'a closed season shows a badge on the profile pokemon stats frame' do
    get pokemon_stats_profile_path(@user.sqid)

    assert_response :success
    assert_select 'h3', text: I18n.t('profiles.pokemon_stats.badges')
  end

  test 'the season badge names the deed and the circle' do
    get pokemon_stats_profile_path(@user.sqid)

    assert_select 'li.border', text: "П'єдестал весняного кола · 26"
  end

  test 'badges follow the day they were awarded' do
    boss = create_raid_boss(dex_id: 145)
    raid = PokemonRaid.create!(pokemon: boss, starts_at: 1.day.ago, ends_at: 6.days.from_now, hp_total: 20_000)
    PokemonRaidBadge.create!(user: @user, pokemon: boss, pokemon_raid: raid, tier: 'strike', created_at: 1.day.ago)
    @user.season_results.update_all(created_at: 2.days.ago)

    get pokemon_stats_profile_path(@user.sqid)

    labels = css_select('li.border').map { |node| node.text.squish }

    assert_equal ["П'єдестал весняного кола · 26", 'Переміг Запдоса'], labels
  end

  test 'a trainer with no badges has no badge row' do
    get pokemon_stats_profile_path(users(:user_two).sqid)

    assert_response :success
    assert_select 'h3', text: I18n.t('profiles.pokemon_stats.badges'), count: 0
  end

  test 'dex completion matches Pokemons::Dex not wild ownership count' do
    completion = Pokemons::Dex.completion(@user)

    get pokemon_stats_profile_path(@user.sqid)

    assert_equal completion.caught, assigns(:pokemon_count)
    assert_equal completion.total, assigns(:total_pokemon)
  end
end
