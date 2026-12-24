# frozen_string_literal: true

require 'test_helper'

class StudioPokemonsTabTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include PokemonBattleHelpers

  test 'a trainer with no Pokémon sees empty party and challenge cards' do
    sign_in User.find(101) # users fixture user_101: no user_pokemons rows

    get tab_studio_path('pokemons'), as: :turbo_stream

    assert_includes response.body, I18n.t('pokemons.party.empty')
    assert_select "turbo-frame#pokemon-leaderboard-screen[src='#{pokemon_leaderboard_path}']"
    assert_not_includes response.body, battle_start_path
  end

  test 'a trainer with Pokémon sees the party details and an opponent' do
    sign_in users(:user_one)

    get tab_studio_path('pokemons'), as: :turbo_stream

    assert_response :success
    assert_includes response.body, 'pokemon-details'
    assert_select "turbo-frame#pokemon-leaderboard-screen[src='#{pokemon_leaderboard_path}']"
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

    assert_select 'h1', text: / · \d{2}\z/
    assert_select "turbo-frame#pokemon-leaderboard-screen[src='#{pokemon_leaderboard_path}']"
  end

  test 'folded party is a dock and details keep a quiet stat line' do
    user = users(:user_one)
    strip = [user.user_pokemons.size, 5].min
    sign_in user

    get tab_studio_path('pokemons')

    assert_select '#pokemon-data-screen [data-panel-fold-target=closed] button', count: strip
    assert_select '#pokemon-data-screen [data-panel-fold-target=closed].gap-1'
    assert_select '#pokemon-details p[data-panel-fold-target=closed]', text: /витривалість/
  end

  test 'the tab keeps arena and party on one page' do
    sign_in users(:user_one)

    get tab_studio_path('pokemons')

    assert_select 'turbo-frame#pokemon-leaderboard-screen'
    assert_select '#pokemon-data-screen'
    assert_select '[role=tablist]', count: 0
  end

  test 'quests, inventory and top start closed' do
    sign_in users(:user_one)

    get tab_studio_path('pokemons')

    assert_select 'details#pokemon-quests:not([open])'
    assert_select 'details#pokemon-inventory:not([open])'
    assert_select 'details#pokemon-top:not([open])'
  end

  test 'the studio header shows dex completion' do
    sign_in users(:user_one)
    completion = Pokemons::Dex.completion(users(:user_one))

    get tab_studio_path('pokemons')

    assert_includes response.body, I18n.t('pokemons.dex.completion', caught: completion.caught, total: completion.total)
    assert_includes response.body, I18n.t('pokemons.dex.seen', seen: completion.seen)
  end

  test 'the studio header stacks the season line on a narrow screen' do
    sign_in users(:user_one)

    get tab_studio_path('pokemons')

    assert_select '#section > div.border-t-brand .flex-col.sm\\:flex-row'
    assert_select '#section h1.whitespace-nowrap', text: / · \d{2}\z/
  end

  test 'open query expands inventory' do
    sign_in users(:user_one)

    get studio_index_path(tab: 'pokemons', open: 'inventory')

    assert_select 'details#pokemon-inventory[open]'
    assert_select 'turbo-frame#pokemon-leaderboard-screen'
  end

  test 'closed folds defer bag, shop and top frames' do
    sign_in users(:user_one)

    get tab_studio_path('pokemons')

    assert_select "turbo-frame#pokemon-bag:not([src])[data-lazy-src='#{pokemon_bag_path}']"
    assert_select "turbo-frame#pokemon-shop:not([src])[data-lazy-src='#{pokemon_shop_path}']"
    assert_select "turbo-frame#pokemon-top-trainers-frame:not([src])[data-lazy-src='#{pokemon_top_trainers_path}']"
  end

  test 'the studio tab has no dex grid' do
    sign_in users(:user_one)

    get tab_studio_path('pokemons')

    assert_select 'turbo-frame#pokemon-dex', count: 0
  end

  test 'open inventory sets src on bag and shop frames' do
    sign_in users(:user_one)

    get studio_index_path(tab: 'pokemons', open: 'inventory')

    assert_select "turbo-frame#pokemon-bag[src='#{pokemon_bag_path}']"
    assert_select "turbo-frame#pokemon-shop[src='#{pokemon_shop_path}']"
  end

  test 'bag endpoint renders trainer items inside the pokemon-bag turbo frame' do
    sign_in users(:user_one)

    get pokemon_bag_path

    assert_response :success
    assert_select 'turbo-frame#pokemon-bag'
  end
end
