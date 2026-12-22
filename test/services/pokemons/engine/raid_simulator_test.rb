# frozen_string_literal: true

require 'test_helper'

module Pokemons
  module Engine
    class RaidSimulatorTest < ActiveSupport::TestCase
      test 'the trainer fields the full attack team against one boss' do
        attacker = TeamSnapshot.new(
          trainer_id: 1,
          combatants: Array.new(3) { |index| combatant(index + 1, base_hp: 40, base_attack: 40) }
        )
        defender = TeamSnapshot.new(trainer_id: 0, combatants: [combatant(-9, base_hp: 220, base_attack: 140)])

        pvp = HpSimulator.call(attacker:, defender:, rng: Random.new(1))
        raid = RaidSimulator.call(attacker:, defender:, rng: Random.new(1))

        assert_equal 1, fielded_attackers(pvp).size
        assert_operator fielded_attackers(raid).size, :>, 1
      end

      private

      def fielded_attackers(result)
        result.events.select { |event| event.type == :round_started }.map { |event| event.data[:attacker] }.uniq
      end

      def combatant(id, base_hp:, base_attack:)
        Combatant.new(id:, character: 'hardy', battle_experience: 10, types: ['normal'], base_hp:, base_attack:)
      end
    end
  end
end
