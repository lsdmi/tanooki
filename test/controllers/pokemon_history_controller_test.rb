# frozen_string_literal: true

require 'test_helper'

class PokemonHistoryControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include PokemonBattleHelpers

  test 'the history frame shows the latest battle' do
    user = users(:user_one)
    create_pokemon_battle(attacker: user, defender: users(:user_two))
    sign_in user

    get pokemon_history_path

    assert_response :success
    assert_select 'turbo-frame#pokemon-history-screen'
    assert_select '#pokemon-history-list'
  end
end
