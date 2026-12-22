# frozen_string_literal: true

module Pokemons
  module Raids
    # Pays every trainer who attacked once the shared bar empties. The prize follows that trainer's damage.
    # A week that ends with HP left is an escape: nobody is rewarded.
    class Settle
      def self.call(raid)
        new(raid).call
      end

      def initialize(raid)
        @raid = raid
      end

      def call
        @raid.with_lock do
          next @raid if @raid.settled_at?

          won = @raid.remaining_hp.zero?
          @raid.update!(settled_at: Time.current, won:)
          award_winners! if won
          Rails.cache.delete(@raid.cache_key_damage)
          @raid
        end
      end

      private

      def award_winners!
        totals = @raid.raid_attacks.group(:user_id).sum(:damage)
        User.where(id: totals.keys).find_each { |user| award!(user, totals[user.id].to_i) }
      end

      def award!(user, damage)
        prize = Reward.for(@raid, damage)
        remember_badge!(user, prize.key)
        prize.items.each { |item_key| Items::Grant.call(user, item_key:) }
        mark_seen!(user)
        Candies::Grant.call(user, amount: prize.candies, reason: 'raid_win', source: @raid)
      end

      def remember_badge!(user, tier)
        badge = PokemonRaidBadge.find_or_initialize_by(user:, pokemon: @raid.pokemon)
        if badge.new_record?
          badge.pokemon_raid = @raid
          badge.created_at = Time.current
        end
        badge.tier = stronger_tier(badge.tier, tier)
        badge.save!
      end

      def stronger_tier(current, incoming)
        ranks = PokemonRaidBadge::TIERS
        held = current.presence || 'join'
        ranks.index(incoming.to_s).to_i > ranks.index(held).to_i ? incoming.to_s : held
      end

      def mark_seen!(user)
        return if PokemonEncounter.exists?(user:, pokemon: @raid.pokemon)

        PokemonEncounter.create!(user:, pokemon: @raid.pokemon, source: 'raid', status: :expired,
                                 expires_at: Time.current, shiny: false)
      end
    end
  end
end
