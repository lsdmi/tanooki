# frozen_string_literal: true

require 'test_helper'

module Pokemons
  module Raids
    class SettleTest < ActiveSupport::TestCase
      include RaidHelpers

      setup do
        create_raid_boss
        @raid = EnsureCurrent.call
        @raid.update!(hp_total: 20_000, damage_dealt: 20_000)
      end

      test 'a light hitter gets the participation prize' do
        strike(users(:user_one), 200)

        Settle.call(@raid)

        assert_equal 5, CandyTransaction.find_by(user: users(:user_one), reason: 'raid_win').amount
        assert_equal 'join', PokemonRaidBadge.find_by(user: users(:user_one), pokemon: @raid.pokemon).tier
      end

      test 'a heavy hitter gets the strike prize' do
        strike(users(:user_two), 2_000)

        Settle.call(@raid)

        assert_equal 15, CandyTransaction.find_by(user: users(:user_two), reason: 'raid_win').amount
        assert_equal 'strike', PokemonRaidBadge.find_by(user: users(:user_two), pokemon: @raid.pokemon).tier
      end

      private

      def strike(user, damage)
        PokemonRaidAttack.create!(pokemon_raid: @raid, user:, damage:, seed: damage,
                                  attacker_team: [], defender_team: [], events: [])
      end
    end
  end
end
