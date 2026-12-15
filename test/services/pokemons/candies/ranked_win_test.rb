# frozen_string_literal: true

require 'test_helper'

module Pokemons
  module Candies
    class RankedWinTest < ActiveSupport::TestCase
      include PokemonBattleHelpers

      setup do
        @user = users(:user_one)
        @opponent = users(:user_two)
        CandyTransaction.where(user: @user).delete_all
        @user.trainer_profile.update!(candies: 0)
        travel_to Time.zone.local(2026, 12, 14, 12)
        @battle = create_pokemon_battle(attacker: @user, defender: @opponent, ranked: true)
      end

      teardown { travel_back }

      test 'grants ranked win candies once under the daily cap' do
        RankedWin.call(@user, battle: @battle)

        assert_equal Balance::RANKED_WIN_CANDIES, @user.trainer_profile.reload.candies
        assert_equal 1, CandyTransaction.where(user: @user, reason: 'ranked_win').count
      end

      test 'stops at the daily cap' do
        Balance::RANKED_WIN_CANDY_DAILY_CAP.times do
          CandyTransaction.create!(user: @user, amount: 1, reason: 'ranked_win')
        end
        @user.trainer_profile.update!(candies: Balance::RANKED_WIN_CANDY_DAILY_CAP)

        RankedWin.call(@user, battle: @battle)

        assert_equal Balance::RANKED_WIN_CANDY_DAILY_CAP, @user.trainer_profile.reload.candies
        assert_equal Balance::RANKED_WIN_CANDY_DAILY_CAP,
                     CandyTransaction.where(user: @user, reason: 'ranked_win').count
      end

      test 'skips unranked battles' do
        @battle.update!(ranked: false)

        RankedWin.call(@user, battle: @battle)

        assert_equal 0, @user.trainer_profile.reload.candies
      end
    end
  end
end
