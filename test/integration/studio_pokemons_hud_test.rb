# frozen_string_literal: true

require 'test_helper'

class StudioPokemonsHudTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test 'the folded dock marks the selected tile' do
    sign_in users(:user_one)

    get tab_studio_path('pokemons')

    assert_select '#pokemon-data-screen .pokemon-dock-tile[aria-pressed=true]'
  end

  test 'the folded details peek wraps on a narrow line' do
    sign_in users(:user_one)

    get tab_studio_path('pokemons')

    assert_select '#pokemon-details p[data-panel-fold-target=closed].text-pretty', text: /витривалість/
  end

  test 'the arena battle button keeps a finger-sized hit target' do
    sign_in users(:user_one)

    get pokemon_leaderboard_path

    assert_select "form[action='#{battle_start_path}'] button.min-h-11.min-w-11", text: 'Бій'
  end

  test 'the roster keeps six slots on one row' do
    sign_in users(:user_one)

    get tab_studio_path('pokemons')

    assert_select '#pokemon-team-roster ol.grid-cols-6'
  end
end
