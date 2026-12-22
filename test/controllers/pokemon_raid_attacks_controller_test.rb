# frozen_string_literal: true

require 'test_helper'

class PokemonRaidAttacksControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include RaidHelpers

  setup do
    @user = users(:user_one)
    create_raid_boss
  end

  test 'studio shows the raid card' do
    sign_in @user

    get studio_index_path(tab: 'pokemons')

    assert_response :success
    assert_select '#pokemon-raid-heading', text: I18n.t('pokemons.raid.title')
    assert_select 'form[action=?][data-turbo-frame=_top]', pokemon_raid_attacks_path
  end

  test 'an attack returns to studio with a damage notice' do
    sign_in @user

    assert_difference('PokemonRaidAttack.count', 1) do
      post pokemon_raid_attacks_path
    end

    attack = PokemonRaidAttack.last

    assert_redirected_to studio_index_path(tab: 'pokemons')
    assert_equal I18n.t('pokemons.raid.struck', damage: attack.damage), flash[:notice]
  end

  test 'the raid card shows one total for the trainer' do
    sign_in @user
    raid = Pokemons::Raids::EnsureCurrent.call
    2.times do |index|
      PokemonRaidAttack.create!(pokemon_raid: raid, user: @user, damage: 100 + index, seed: index,
                                attacker_team: [], defender_team: [], events: [])
    end

    get studio_index_path(tab: 'pokemons')

    assert_select 'p', text: /#{I18n.t('pokemons.raid.own')}\s+201/
    assert_select 'a', text: 'Повтор', count: 0
  end

  test 'guests cannot attack' do
    assert_no_difference('PokemonRaidAttack.count') do
      post pokemon_raid_attacks_path
    end

    assert_redirected_to new_user_session_path
  end
end
