# frozen_string_literal: true

module Pokemons
  module Raids
    # The weekly boss as an engine combatant. Negative ids keep it off user_pokemon ids; scaled base_hp is stored
    # on the snapshot so the fight HP matches the shared bar.
    module Boss
      CHARACTER = 'hardy'

      def self.combatant_id(pokemon)
        -pokemon.id
      end

      def self.snapshot(pokemon)
        Engine::TeamSnapshot.new(
          trainer_id: 0,
          combatants: [combatant(pokemon)]
        )
      end

      def self.combatant(pokemon)
        Engine::Combatant.new(
          id: combatant_id(pokemon),
          character: CHARACTER,
          battle_experience: Balance::RAID_BOSS_EXPERIENCE,
          types: pokemon.pokemon_types.map(&:key),
          base_hp: scaled_base_hp(pokemon),
          base_attack: pokemon.base_attack
        )
      end

      def self.stored(pokemon)
        combatant(pokemon).to_h.merge(pokemon_id: pokemon.id, shiny: false)
      end

      def self.combat_hp(pokemon)
        Engine::HpBalance::V2.hp(combatant(pokemon))
      end

      def self.scaled_base_hp(pokemon)
        exponent = Engine::HpBalance::V2.stat_exponent
        (pokemon.base_hp * (Balance::RAID_BOSS_HP_FACTOR**(1.0 / exponent))).round
      end
    end
  end
end
