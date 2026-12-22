# frozen_string_literal: true

require 'test_helper'

module Pokemons
  class FriendlyChallengeTest < ActiveSupport::TestCase
    include PokemonBattleHelpers

    setup do
      @attacker = users(:user_one)
      @defender = users(:user_two)
    end

    test 'available when both trainers have a party' do
      assert FriendlyChallenge.available?(@attacker, @defender)
    end

    test 'unavailable for yourself, a guest, or a trainer with no party' do
      assert_not FriendlyChallenge.available?(@attacker, @attacker)
      assert_not FriendlyChallenge.available?(nil, @defender)
      assert_not FriendlyChallenge.available?(@attacker, User.find(101))
    end

    test 'fights unranked and leaves ratings alone' do
      ratings = -> { [@attacker, @defender].map { |user| user.trainer_profile.reload.glicko_rating } }

      result = nil
      assert_no_changes(ratings) { result = FriendlyChallenge.call(@attacker, @defender) }

      assert_predicate result, :ok?
      assert_equal [false, true, 0, 0],
                   result.battle.values_at(:ranked, :friendly, :rating_delta_attacker, :rating_delta_defender)
    end

    test 'leaves the battle clocks and the pinned opponent alone' do
      stamped = 1.hour.ago
      @attacker.trainer_profile.update!(last_battle_at: stamped, pinned_opponent_id: @defender.id,
                                        pinned_until: 1.hour.from_now)
      @defender.trainer_profile.update!(last_battle_at: stamped)

      FriendlyChallenge.call(@attacker, @defender)

      assert_equal [stamped.to_i, stamped.to_i, @defender.id],
                   [@attacker.trainer_profile.reload.last_battle_at.to_i,
                    @defender.trainer_profile.reload.last_battle_at.to_i,
                    @attacker.trainer_profile.pinned_opponent_id]
      assert BattleLeaderboardCooldown.call(@attacker)
    end

    test 'stores a battle that replays to the same events' do
      battle = FriendlyChallenge.call(@attacker, @defender).battle

      assert_equal PokemonBattle.serialize(battle.replay.events), battle.events
    end

    test 'saves the experience the engine decided' do
      before = UserPokemon.where(user_id: [@attacker.id, @defender.id]).pluck(:id, :battle_experience).to_h
      result = FriendlyChallenge.call(@attacker, @defender).battle.replay

      assert_equal before.merge(result.experience),
                   UserPokemon.where(user_id: [@attacker.id, @defender.id]).pluck(:id, :battle_experience).to_h
    end

    test 'refuses a self challenge and a trainer with no party' do
      assert_equal :self, FriendlyChallenge.call(@attacker, @attacker).error
      assert_equal :no_party, FriendlyChallenge.call(@attacker, User.find(101)).error
      assert_equal 0, PokemonBattle.where(friendly: true).count
    end

    test 'refuses once the daily cap is spent' do
      Balance::FRIENDLY_CHALLENGE_DAILY_CAP.times do
        create_pokemon_battle(attacker: @attacker, defender: @defender, friendly: true, ranked: false)
      end

      assert_no_difference('PokemonBattle.count') do
        assert_equal :daily_cap, FriendlyChallenge.call(@attacker, @defender).error
      end
    end

    test 'a second challenge against the same trainer inside the debounce window is refused' do
      assert_predicate FriendlyChallenge.call(@attacker, @defender), :ok?

      assert_no_difference('PokemonBattle.count') do
        assert_equal :busy, FriendlyChallenge.call(@attacker, @defender).error
      end
    end

    test 'a friendly fight makes the next ranked meeting unranked' do
      FriendlyChallenge.call(@attacker, @defender)
      Matchmaker.new(@attacker).opponent
      @attacker.trainer_profile.update!(last_battle_at: 5.hours.ago)

      BattleStart.new(@attacker).call

      assert_not PokemonBattle.order(:id).last.ranked?
    end
  end
end
