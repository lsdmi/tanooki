# frozen_string_literal: true

require 'test_helper'

module Pokemons
  module Raids
    class RewardTest < ActiveSupport::TestCase
      setup do
        @raid = PokemonRaid.new(hp_total: 20_000)
      end

      test 'any damage starts at the participation prize' do
        prize = Reward.for(@raid, 1)

        assert_equal :join, prize.key
        assert_equal 5, prize.candies
        assert_empty prize.items
      end

      test 'five percent of the bar unlocks the hit prize' do
        prize = Reward.for(@raid, 1_000)

        assert_equal :hit, prize.key
        assert_equal ['x_attack'], prize.items
      end

      test 'ten percent of the bar unlocks the strike prize' do
        prize = Reward.for(@raid, 2_000)

        assert_equal :strike, prize.key
        assert_equal %w[x_attack protein], prize.items
      end
    end
  end
end
