# frozen_string_literal: true

require 'test_helper'

module Pokemons
  class StudioTabTest < ActiveSupport::TestCase
    include PokemonBattleHelpers

    test 'stores the user' do
      user = users(:user_one)
      tab = StudioTab.new(user)

      assert_equal user, tab.user
    end

    test 'loads pokemons from the same query as UserPokemonListQuery' do
      user = users(:user_one)
      tab = StudioTab.new(user)

      assert_equal UserPokemonListQuery.new(user).call.to_a, tab.pokemons.to_a
    end

    test 'with no pokemons has empty party and no selected pokemon or evolution' do
      user = User.find(101) # users fixture user_101: no user_pokemons rows
      tab = StudioTab.new(user)

      assert_empty tab.pokemons
      assert_nil tab.selected_pokemon
      assert_nil tab.evolution
    end

    test 'with no pokemons keeps the season board but skips opponent and battle history' do
      user = User.find(101) # users fixture user_101: no user_pokemons rows
      tab = StudioTab.new(user)

      assert_instance_of DexLeaderboard, tab.dex_leaderboard
      assert_nil tab.opponent
      assert_nil tab.battle_history
    end

    test 'with pokemons sets selected pokemon and its next evolution from the first entry' do
      user = users(:user_one)
      tab = StudioTab.new(user)

      first = UserPokemonListQuery.new(user).call.first

      assert_equal first, tab.selected_pokemon
      assert_equal pokemon_evolutions(:one_to_two), tab.evolution
    end

    test 'with pokemons sets battle history from the user' do
      user = users(:user_one)
      tab = StudioTab.new(user)
      log = user.latest_battle

      if log.nil?
        assert_nil tab.battle_history
      else
        assert_equal log, tab.battle_history
      end
    end

    test 'the defender sees a battle fought against them right away' do
      user = users(:user_one)
      StudioTab.new(user)
      battle = create_pokemon_battle(attacker: users(:user_two), defender: user)

      assert_equal battle, StudioTab.new(user).battle_history
    end

    test 'defer_arena skips the opponent pin and battle history' do
      user = users(:user_one)
      tab = StudioTab.new(user, defer_arena: true)

      assert_nil tab.opponent
      assert_nil tab.battle_history
      assert_nil user.trainer_profile.reload.pinned_opponent_id
    end

    test 'with pokemons shows and pins the matchmaker opponent' do
      user = users(:user_one)
      tab = StudioTab.new(user)

      assert_equal users(:user_two), tab.opponent
      assert_equal users(:user_two).id, user.trainer_profile.reload.pinned_opponent_id
    end

    test 'with pokemons offers a reroll until one is used' do
      user = users(:user_one)

      assert_predicate StudioTab.new(user), :reroll_available?
      Matchmaker.new(user).reroll!

      assert_not_predicate StudioTab.new(user.reload), :reroll_available?
    end

    test 'a fresh catch shows up in the party right away' do
      user = users(:user_one)
      StudioTab.new(user)
      CollectionUpdater.new(pokemon_id: pokemons(:four).id, user_id: user.id).trap

      assert_includes StudioTab.new(user).pokemons.map(&:pokemon), pokemons(:four)
    end

    test 'with pokemons exposes dex leaderboard' do
      user = users(:user_one)
      tab = StudioTab.new(user)

      assert_instance_of DexLeaderboard, tab.dex_leaderboard
      assert_equal 1, tab.dex_leaderboard.rank_for(user)
    end

    test 'claim_visit exposes defense away and stamps the studio visit' do
      user = users(:user_one)
      user.trainer_profile.update!(last_studio_visit_at: 1.day.ago)
      create_pokemon_battle(attacker: users(:user_two), defender: user, winner: user, created_at: 2.hours.ago)

      tab = StudioTab.new(user, claim_visit: true)

      assert_equal [1, 0], [tab.defense_away.wins, tab.defense_away.losses]
      assert_not_nil user.trainer_profile.reload.last_studio_visit_at
    end

    test 'without claim_visit leaves the away report empty' do
      user = users(:user_one)
      user.trainer_profile.update!(last_studio_visit_at: 1.day.ago)
      create_pokemon_battle(attacker: users(:user_two), defender: user, winner: users(:user_two),
                            created_at: 1.hour.ago)

      tab = StudioTab.new(user)

      assert_equal DefenseAway::NONE, tab.defense_away
      assert_in_delta 1.day.ago, user.trainer_profile.reload.last_studio_visit_at, 1.second
    end
  end
end
