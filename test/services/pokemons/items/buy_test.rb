# frozen_string_literal: true

require 'test_helper'

module Pokemons
  module Items
    class BuyTest < ActiveSupport::TestCase
      setup do
        Shop.reload!
        Catalog.reload!
        @user = users(:user_one)
        TrainerItem.where(user: @user).delete_all
        CandyTransaction.where(user: @user).delete_all
        @price = Shop.price_for('protein')
        @user.trainer_profile.update!(candies: @price)
      end

      test 'buys a shop item for candies' do
        notice = Buy.call(@user, item_key: 'protein')

        assert_match(/Протеїн/, notice)
        assert_equal 0, @user.trainer_profile.reload.candies
        assert_equal 1, TrainerItem.find_by!(user: @user, item_key: 'protein').quantity
      end

      test 'writes a shop ledger debit' do
        Buy.call(@user, item_key: 'protein')

        assert_equal(-@price, CandyTransaction.find_by!(user: @user, reason: 'shop').amount)
      end

      test 'refuses when candies are short' do
        @user.trainer_profile.update!(candies: @price - 1)

        assert_nil Buy.call(@user, item_key: 'protein')
        assert_equal @price - 1, @user.trainer_profile.reload.candies
      end
    end
  end
end
