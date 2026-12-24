# frozen_string_literal: true

require 'test_helper'

class PokemonLeaderboardControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test 'the arena frame renders the duel for a trainer with a party' do
    sign_in users(:user_one)

    get pokemon_leaderboard_path

    assert_response :success
    assert_select 'turbo-frame#pokemon-leaderboard-screen [aria-label=Арена]'
    assert_select "form[action='#{battle_start_path}']"
  end

  test 'the arena frame tells a trainer with no party to catch first' do
    sign_in User.find(101)

    get pokemon_leaderboard_path

    assert_includes response.body, I18n.t('pokemons.opponent.no_party')
  end
end
