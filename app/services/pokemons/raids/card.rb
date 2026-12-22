# frozen_string_literal: true

module Pokemons
  module Raids
    # Studio arena card: shared bar (cached damage), today's leftover attacks, the trainer's total, top damage.
    class Card
      TOP = 5

      attr_reader :raid, :user, :attacks_left, :own_damage, :reward, :next_reward, :leaders

      def initialize(user)
        @user = user
        @raid = EnsureCurrent.call
        return unless @raid

        @raid = PokemonRaid.includes(pokemon: { sprite_attachment: :blob }).find(@raid.id)
        @damage_dealt = cached_damage
        @attacks_left = @raid.open? ? Allowance.remaining(user) : 0
        @own_damage = @raid.raid_attacks.where(user:).sum(:damage)
        assign_prize
        @leaders = load_leaders
      end

      def remaining_hp
        [@raid.hp_total - @damage_dealt, 0].max
      end

      def percent_left
        return 0 unless @raid

        ((remaining_hp * 100.0) / @raid.hp_total).clamp(0, 100).round
      end

      private

      def assign_prize
        prize = Reward.new(@raid, @own_damage)
        @reward = prize.tier
        @next_reward = prize.next_tier
      end

      def cached_damage
        Rails.cache.fetch(@raid.cache_key_damage) { @raid.damage_dealt }
      end

      def load_leaders
        totals = @raid.raid_attacks.group(:user_id).sum(:damage)
        ranked = totals.sort_by { |_, damage| -damage }.first(TOP)
        users = User.where(id: ranked.map(&:first)).index_by(&:id)
        ranked.filter_map do |user_id, damage|
          trainer = users[user_id]
          { user: trainer, damage: } if trainer
        end
      end
    end
  end
end
