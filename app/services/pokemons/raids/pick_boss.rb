# frozen_string_literal: true

module Pokemons
  module Raids
    # Chooses this week's boss. A win locks that form for a year; an escape leaves it eligible.
    # Last week's boss sits out while anyone else can appear.
    class PickBoss
      def self.call(starts_at, rng: Random.new)
        new(starts_at, rng).call
      end

      def initialize(starts_at, rng)
        @starts_at = starts_at
        @rng = rng
      end

      def call
        pool = Pokemon.raid_boss.to_a
        return if pool.empty?

        eligible = pool.reject { |boss| locked?(boss) }
        eligible = [oldest_locked(pool)] if eligible.empty?
        without_previous(eligible).sample(random: @rng)
      end

      private

      def locked?(boss)
        won_at = last_win_at(boss)
        won_at.present? && won_at > Balance::RAID_BOSS_LOCK.ago
      end

      def oldest_locked(pool)
        pool.min_by { |boss| last_win_at(boss) || Time.zone.at(0) }
      end

      def last_win_at(boss)
        PokemonRaid.where(pokemon: boss, won: true).maximum(:settled_at)
      end

      def without_previous(eligible)
        previous_id = PokemonRaid.where(starts_at: ...@starts_at).order(:starts_at).last&.pokemon_id
        return eligible if previous_id.nil? || eligible.size < 2

        eligible.reject { |boss| boss.id == previous_id }
      end
    end
  end
end
