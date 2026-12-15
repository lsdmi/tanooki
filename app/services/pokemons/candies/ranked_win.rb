# frozen_string_literal: true

module Pokemons
  module Candies
    # Small candy payout for a ranked win, capped per Europe/Kyiv day.
    class RankedWin
      def self.call(user, battle:, profile: nil)
        new(user, profile:).call(battle:)
      end

      def initialize(user, profile: nil)
        @user = user
        @profile = profile
      end

      def call(battle:)
        return unless battle.ranked?

        amount = grantable_amount
        return if amount <= 0

        Grant.call(@user, amount:, reason: 'ranked_win', source: battle, profile: @profile)
      end

      private

      def grantable_amount
        earned = CandyTransaction.where(user_id: @user.id, reason: 'ranked_win', created_at: day_range).sum(:amount)
        remaining = Balance::RANKED_WIN_CANDY_DAILY_CAP - earned
        return 0 if remaining <= 0

        [Balance::RANKED_WIN_CANDIES, remaining].min
      end

      def day_range
        Time.zone.today.all_day
      end
    end
  end
end
