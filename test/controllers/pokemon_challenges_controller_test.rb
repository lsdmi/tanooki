# frozen_string_literal: true

require 'test_helper'

class PokemonChallengesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include PokemonBattleHelpers

  setup do
    @attacker = users(:user_one)
    @defender = users(:user_two)
    sign_in @attacker
  end

  test 'a signed-in trainer sees the challenge on another profile' do
    get pokemon_stats_profile_path(@defender.sqid)

    assert_select 'form[action=?]', pokemon_challenge_profile_path(@defender.sqid)
    assert_select 'button', text: I18n.t('profiles.pokemon_stats.challenge')
    assert_select 'p.w-full', text: I18n.t('profiles.pokemon_stats.challenge_hint')
  end

  test 'the challenge is hidden on your own profile and for guests' do
    get pokemon_stats_profile_path(@attacker.sqid)

    assert_select 'form[action=?]', pokemon_challenge_profile_path(@attacker.sqid), count: 0

    sign_out @attacker
    get pokemon_stats_profile_path(@defender.sqid)

    assert_select 'button', text: I18n.t('profiles.pokemon_stats.challenge'), count: 0
  end

  test 'challenge fights the profile owner and opens the battle' do
    post pokemon_challenge_profile_path(@defender.sqid), params: { defender: User.find(101).id }

    battle = PokemonBattle.last

    assert_redirected_to pokemon_battle_path(battle)
    assert_equal [@attacker.id, @defender.id, false, true],
                 battle.values_at(:attacker_id, :defender_id, :ranked, :friendly)
  end

  test 'challenge works while the ranked battle rest is running' do
    @attacker.trainer_profile.update!(last_battle_at: Time.current)

    assert_difference('PokemonBattle.count', 1) do
      post pokemon_challenge_profile_path(@defender.sqid)
    end

    assert_predicate PokemonBattle.last, :friendly?
  end

  test 'the battle page names a friendly challenge' do
    post pokemon_challenge_profile_path(@defender.sqid)
    follow_redirect!

    assert_select 'p', text: I18n.t('pokemons.battle.friendly')
  end

  test 'self challenge is refused' do
    assert_no_difference('PokemonBattle.count') do
      post pokemon_challenge_profile_path(@attacker.sqid)
    end

    assert_redirected_to profile_path(@attacker.sqid)
    assert_equal I18n.t('pokemons.alerts.challenge_self'), flash[:alert]
  end

  test 'challenges are rate limited per user' do
    5.times { post pokemon_challenge_profile_path(@defender.sqid) }
    post pokemon_challenge_profile_path(@defender.sqid)

    assert_redirected_to profile_path(@defender.sqid)
    assert_equal I18n.t('pokemons.alerts.rate_limited'), flash[:alert]
  end

  test 'guest cannot start a challenge' do
    sign_out @attacker

    assert_no_difference('PokemonBattle.count') do
      post pokemon_challenge_profile_path(@defender.sqid)
    end

    assert_redirected_to new_user_session_path
  end

  test 'unknown profile redirects home' do
    post pokemon_challenge_profile_path('invalid_sqid')

    assert_redirected_to root_path
  end
end
