# frozen_string_literal: true

require 'test_helper'

module Pokemons
  module Candies
    class SpendTest < ActiveSupport::TestCase
      setup do
        @user = users(:user_one)
        CandyTransaction.where(user: @user).delete_all
        @user.trainer_profile.update!(candies: 10)
      end

      test 'debits candies and writes a negative ledger row' do
        assert Spend.call(@user, amount: 4, reason: 'shop')
        assert_equal 6, @user.trainer_profile.reload.candies
        row = CandyTransaction.find_by!(user: @user, reason: 'shop')

        assert_equal(-4, row.amount)
      end

      test 'returns false when the balance is too low' do
        assert_not Spend.call(@user, amount: 11, reason: 'shop')
        assert_equal 10, @user.trainer_profile.reload.candies
        assert_equal 0, CandyTransaction.where(user: @user).count
      end
    end
  end
end
