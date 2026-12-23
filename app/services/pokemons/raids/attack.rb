# frozen_string_literal: true

module Pokemons
  module Raids
    # One strike on the weekly boss. Damage before the team faints is added to the shared bar, capped at
    # remaining HP. Does not stamp the arena rest and does not grant battle experience.
    class Attack
      Result = Data.define(:attack, :error) do
        def ok? = error.nil?
      end

      def self.call(user)
        new(user).call
      end

      def initialize(user)
        @user = user
      end

      def call
        raid = EnsureCurrent.call
        return Result.new(attack: nil, error: :closed) unless raid&.open?
        return Result.new(attack: nil, error: :no_party) unless @user.user_pokemons.exists?

        ApplicationRecord.transaction { strike(raid) }
      end

      private

      def strike(raid)
        raid.lock!
        ActiveRecord::Associations::Preloader.new(records: [@user], associations: :trainer_profile).call
        profile = @user.trainer_profile
        profile.lock!
        refusal = refusal_under_lock(raid)
        return Result.new(attack: nil, error: refusal) if refusal

        Result.new(attack: fight!(raid, profile), error: nil)
      end

      def refusal_under_lock(raid)
        return :closed unless raid.open?
        return :spent if Allowance.remaining(@user).zero?

        nil
      end

      def fight!(raid, profile)
        teams = Teams.new(@user, raid.pokemon, attack_bonus: x_attack_bonus(profile))
        seed = PokemonBattle.new_seed
        result = Engine::RaidSimulator.call(attacker: teams.attacker_snapshot, defender: teams.defender_snapshot,
                                            rng: Random.new(seed))
        persist!(raid, teams, seed, result)
      end

      def persist!(raid, teams, seed, result)
        applied = [damage_to_boss(result, Boss.combatant_id(raid.pokemon)), raid.remaining_hp].min
        attack = record_attack!(raid, teams, seed, result, applied)
        commit_damage!(raid, applied)
        Seen.mark!(@user, raid.pokemon)
        Candies::Grant.call(@user, amount: Balance::RAID_ATTACK_CANDIES, reason: 'raid_attack', source: attack)
        Settle.call(raid) if raid.remaining_hp.zero?
        attack
      end

      def commit_damage!(raid, applied)
        raid.update!(damage_dealt: raid.damage_dealt + applied)
        Rails.cache.write(raid.cache_key_damage, raid.damage_dealt)
      end

      def record_attack!(raid, teams, seed, result, applied)
        PokemonRaidAttack.create!(
          pokemon_raid: raid, user: @user, damage: applied, seed:,
          attacker_team: teams.stored_attacker, defender_team: teams.stored_defender,
          events: PokemonBattle.serialize(result.events)
        )
      end

      def damage_to_boss(result, boss_id)
        result.events.sum do |event|
          next 0 unless event.type == :hit && event.data[:target] == boss_id

          event.data[:damage].to_f
        end.round
      end

      def x_attack_bonus(profile)
        return 1.0 unless profile.item_effect('x_attack')

        profile.write_item_effect!('x_attack', nil)
        1.2
      end
    end
  end
end
