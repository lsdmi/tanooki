# frozen_string_literal: true

module Pokemons
  module Raids
    # Victory prize for one trainer. The bar is a share of this week's HP, so a bigger boss asks for more damage.
    # Everyone who attacked still gets the badge; candies and items grow with the share.
    class Reward
      Tier = Data.define(:key, :share, :candies, :items)

      TIERS = [
        Tier.new(key: :strike, share: 0.10, candies: 15, items: %w[x_attack protein]),
        Tier.new(key: :hit, share: 0.05, candies: 10, items: %w[x_attack]),
        Tier.new(key: :join, share: 0.0, candies: 5, items: [])
      ].freeze

      def self.for(raid, damage)
        new(raid, damage).tier
      end

      def self.threshold(raid, tier)
        (raid.hp_total * tier.share).ceil
      end

      def initialize(raid, damage)
        @raid = raid
        @damage = damage.to_i
      end

      def tier
        TIERS.find { |candidate| @damage >= self.class.threshold(@raid, candidate) }
      end

      def next_tier
        TIERS.reverse.find { |candidate| @damage < self.class.threshold(@raid, candidate) }
      end
    end
  end
end
