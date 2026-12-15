# frozen_string_literal: true

require 'test_helper'

class StudioPokemonsTabTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include PokemonBattleHelpers

  test 'a trainer with no Pokémon sees empty party and challenge cards' do
    sign_in User.find(101) # users fixture user_101: no user_pokemons rows

    get tab_studio_path('pokemons'), as: :turbo_stream

    assert_includes response.body, I18n.t('pokemons.party.empty')
    assert_includes response.body, I18n.t('pokemons.opponent.no_party')
    assert_not_includes response.body, battle_start_path
  end

  test 'a trainer with Pokémon sees the party details and an opponent' do
    sign_in users(:user_one)

    get tab_studio_path('pokemons'), as: :turbo_stream

    assert_response :success
    assert_includes response.body, 'pokemon-details'
    assert_includes response.body, battle_start_path
  end

  test 'a trainer with Pokémon sees the roster picker shell' do
    sign_in users(:user_one)

    get tab_studio_path('pokemons')

    assert_select '#pokemon-team-roster'
    assert_select '[data-controller~=pokemon-team]'
  end

  test 'a trainer with Pokémon sees attack and defense roster labels' do
    sign_in users(:user_one)

    get tab_studio_path('pokemons')

    assert_select '#pokemon-team-roster', text: /Напад/
    assert_select '#pokemon-team-roster', text: /Оборона/
  end

  test 'the tab opens with the season line and the arena stage' do
    sign_in users(:user_one)

    get tab_studio_path('pokemons')

    assert_select 'h1', text: /Сезон/
    assert_select '[aria-label=Арена]'
  end

  test 'folded party is an overlapping dock and details keep a quiet stat line' do
    user = users(:user_one)
    strip = [user.user_pokemons.size, 5].min
    sign_in user

    get tab_studio_path('pokemons')

    assert_select '#pokemon-data-screen [data-panel-fold-target=closed] button', count: strip
    assert_select '#pokemon-details p[data-panel-fold-target=closed]', text: /витривалість/
  end

  test 'the tab renders five labeled panes' do
    sign_in users(:user_one)

    get tab_studio_path('pokemons')

    assert_select '[role=tablist] [role=tab]', count: 5
  end

  test 'pane query opens inventory instead of arena' do
    sign_in users(:user_one)

    get studio_index_path(tab: 'pokemons', pane: 'inventory')

    assert_select '#pokemon-pane-inventory:not([hidden])'
    assert_select '#pokemon-pane-arena[hidden]'
    assert_select '#pokemon-tab-inventory[aria-selected=true]'
  end

  test 'default arena pane defers bag shop and dex frames until selected' do
    sign_in users(:user_one)

    get tab_studio_path('pokemons')

    assert_select "turbo-frame#pokemon-bag:not([src])[data-lazy-src='#{pokemon_bag_path}']"
    assert_select "turbo-frame#pokemon-shop:not([src])[data-lazy-src='#{pokemon_shop_path}']"
    assert_select "turbo-frame#pokemon-dex:not([src])[data-lazy-src='#{pokemon_dex_path}']"
  end

  test 'inventory pane sets src on bag and shop frames' do
    sign_in users(:user_one)

    get studio_index_path(tab: 'pokemons', pane: 'inventory')

    assert_select "turbo-frame#pokemon-bag[src='#{pokemon_bag_path}']"
    assert_select "turbo-frame#pokemon-shop[src='#{pokemon_shop_path}']"
    assert_select 'turbo-frame#pokemon-dex:not([src])'
  end

  test 'bag endpoint renders trainer items inside the pokemon-bag turbo frame' do
    sign_in users(:user_one)

    get pokemon_bag_path

    assert_response :success
    assert_select 'turbo-frame#pokemon-bag'
  end
end
