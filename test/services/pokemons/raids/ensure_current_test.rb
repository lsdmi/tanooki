# frozen_string_literal: true

require 'test_helper'

module Pokemons
  module Raids
    class EnsureCurrentTest < ActiveSupport::TestCase
      include RaidHelpers

      setup do
        @boss = create_raid_boss
        @starts_at, = EnsureCurrent.window
      end

      test 'the bar follows last week raid attackers and the boss combat hp' do
        strike(users(:user_one), @starts_at - 2.days)
        strike(users(:user_two), @starts_at - 1.day)

        raid = EnsureCurrent.call

        assert_equal 8_000, raid.hp_total
      end

      test 'a thinner boss gets a shorter bar than Zapdos' do
        @boss.update!(base_hp: 35)
        strike(users(:user_one), @starts_at - 1.day)

        raid = EnsureCurrent.call

        assert_operator raid.hp_total, :<, 4_000
        assert_operator raid.hp_total, :>, 3_000
      end

      test 'with no raid attacks the bar falls back to active trainers' do
        trainer_profiles(:user_two).update!(last_training_at: @starts_at - 1.day)

        raid = EnsureCurrent.call

        assert_equal 4_000, raid.hp_total
      end

      private

      def strike(user, at)
        raid = previous_raid(at)
        PokemonRaidAttack.create!(pokemon_raid: raid, user:, damage: 100, seed: user.id,
                                  attacker_team: [], defender_team: [], events: [], created_at: at)
      end

      def previous_raid(at)
        starts_at = at.beginning_of_week(:monday)
        PokemonRaid.find_or_create_by!(starts_at:) do |row|
          row.assign_attributes(pokemon: @boss, ends_at: starts_at + 7.days, hp_total: 20_000,
                                damage_dealt: 0, settled_at: at, won: false)
        end
      end
    end
  end
end
