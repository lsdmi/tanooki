# frozen_string_literal: true

module Pokemons
  module Engine
    # Version 2 fight of a full attack team against one boss. PvP still caps both sides at the smaller team;
    # a raid must not shrink the trainer to a single Pokémon just because the boss stands alone.
    class RaidSimulator < HpSimulator
      VERSION = HpSimulator::VERSION

      private

      def roster(snapshots)
        {
          attacker: fielded(snapshots[:attacker], [balance.team_size, snapshots[:attacker].combatants.size].min),
          defender: fielded(snapshots[:defender], 1)
        }
      end
    end
  end
end
