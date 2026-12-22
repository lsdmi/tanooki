# frozen_string_literal: true

require 'test_helper'

module Pokemons
  module Raids
    class PickBossTest < ActiveSupport::TestCase
      include RaidHelpers

      setup do
        @starts_at, = EnsureCurrent.window
        @zapdos = create_raid_boss(dex_id: 145)
        @mewtwo = create_raid_boss(dex_id: 150)
      end

      test 'a boss beaten this year stays out of the pool' do
        record_raid(@zapdos, won: true, settled_at: 2.weeks.ago)

        chosen = Array.new(8) { PickBoss.call(@starts_at, rng: Random.new(1)) }

        assert_equal [@mewtwo], chosen.uniq
      end

      test 'an escaped boss can return' do
        record_raid(@zapdos, won: false, settled_at: 2.weeks.ago)
        record_raid(@mewtwo, won: true, settled_at: 3.weeks.ago)

        assert_equal @zapdos, PickBoss.call(@starts_at, rng: Random.new(1))
      end

      test 'last week boss sits out when another boss is free' do
        record_raid(@zapdos, won: false, settled_at: 1.day.ago, starts_at: @starts_at - 7.days)

        assert_equal @mewtwo, PickBoss.call(@starts_at, rng: Random.new(1))
      end

      private

      def record_raid(boss, won:, settled_at:, starts_at: settled_at.beginning_of_week(:monday))
        PokemonRaid.create!(pokemon: boss, starts_at:, ends_at: starts_at + 7.days,
                            hp_total: 20_000, damage_dealt: won ? 20_000 : 100,
                            settled_at:, won:)
      end
    end
  end
end
