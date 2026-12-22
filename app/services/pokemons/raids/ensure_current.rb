# frozen_string_literal: true

module Pokemons
  module Raids
    # Opens this week's boss and settles finished raids. Studio and the attack endpoint call this so a week
    # still turns over when the production job is not running (development).
    class EnsureCurrent
      def self.call
        new.call
      end

      def self.window(at = Time.zone.now)
        start = at.in_time_zone.beginning_of_week(:monday)
        [start, start + 7.days]
      end

      def call
        settle_finished!
        PokemonRaid.current.first || open!
      end

      private

      def settle_finished!
        finished = PokemonRaid.where(settled_at: nil)
                              .where('ends_at <= ? OR damage_dealt >= hp_total', Time.current)
        finished.find_each { |raid| Settle.call(raid) }
      end

      def open!
        starts_at, ends_at = self.class.window
        boss = PickBoss.call(starts_at)
        return unless boss

        PokemonRaid.create!(pokemon: boss, starts_at:, ends_at:, hp_total: hp_for(starts_at, boss))
      rescue ActiveRecord::RecordNotUnique
        PokemonRaid.find_by!(starts_at:)
      end

      def hp_for(starts_at, boss)
        people = people_count((starts_at - 7.days)...starts_at)
        scale = Boss.combat_hp(boss) / reference_combat_hp
        (people * Balance::RAID_HP_PER_ACTIVE * scale).round
      end

      def people_count(range)
        raiders = PokemonRaidAttack.where(created_at: range).distinct.count(:user_id)
        return raiders if raiders.positive?

        [active_count(range), 1].max
      end

      def reference_combat_hp
        Boss.combat_hp(Pokemon.new(id: 0, base_hp: Balance::RAID_REFERENCE_BASE_HP, base_attack: 1))
      end

      def active_count(range)
        ids = TrainerProfile.where(last_catch_at: range).pluck(:user_id)
        ids.concat(TrainerProfile.where(last_training_at: range).pluck(:user_id))
        ids.concat(PokemonBattle.where(created_at: range).distinct.pluck(:attacker_id))
        ids.uniq.size
      end
    end
  end
end
