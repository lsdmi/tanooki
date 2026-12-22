# frozen_string_literal: true

module Pokemons
  module Raids
    # Attacker's 5.1 attack team against one boss snapshot. Same combatant packing as BattleTeams.
    class Teams
      attr_reader :user, :boss

      def initialize(user, boss, attack_bonus: 1.0)
        @user = user
        @boss = boss
        @attack_bonus = attack_bonus.to_f
        roster = TeamRoster.new(user, :attack).records
        @records = UserPokemon.where(id: roster.map(&:id)).includes(pokemon: :pokemon_types).index_by(&:id)
        @roster = roster
      end

      def attacker_snapshot
        Engine::TeamSnapshot.new(trainer_id: user.id, combatants: attacker_combatants.map(&:first))
      end

      def defender_snapshot
        Boss.snapshot(boss)
      end

      def stored_attacker
        attacker_combatants.map do |combatant, record|
          combatant.to_h.merge(pokemon_id: record.pokemon_id, shiny: record.shiny?)
        end
      end

      def stored_defender
        [Boss.stored(boss)]
      end

      private

      def attacker_combatants
        @attacker_combatants ||= @roster.filter_map do |record|
          loaded = @records[record.id] || record
          [combatant(loaded), loaded]
        end
      end

      def combatant(record)
        species = record.pokemon
        hp = shiny_stat(species.base_hp, record)
        attack = shiny_stat(species.base_attack, record)
        attack = (attack * @attack_bonus).round if @attack_bonus > 1
        Engine::Combatant.new(id: record.id, character: record.character,
                              battle_experience: record.battle_experience, types: species.types.map(&:key),
                              base_hp: hp, base_attack: attack)
      end

      def shiny_stat(value, record)
        return value unless record.shiny?

        (value * Balance::SHINY_STAT_BONUS).round
      end
    end
  end
end
