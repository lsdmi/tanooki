# frozen_string_literal: true

module Pokemons
  module Candies
    # Debits candies under an already-locked trainer profile (or locks if +profile+ is omitted).
    # Returns true when the spend landed, false when the balance is too low.
    class Spend
      def self.call(user, amount:, reason:, source: nil, profile: nil)
        new(user, profile:).call(amount:, reason:, source:)
      end

      def initialize(user, profile: nil)
        @user = user
        @profile = profile
      end

      def call(amount:, reason:, source: nil)
        debit = amount.to_i.abs
        return true if debit.zero?

        debit_with_lock!(debit, reason, source) == :ok
      end

      private

      def debit_with_lock!(debit, reason, source)
        return debit!(debit, reason, source) if @profile

        @user.trainer_profile.with_lock do
          @profile = @user.trainer_profile
          debit!(debit, reason, source)
        end
      end

      def debit!(debit, reason, source)
        return :insufficient unless enough?(debit)

        @profile.update!(candies: @profile.candies - debit)
        CandyTransaction.create!(user: @user, amount: -debit, reason: reason.to_s, source:)
        :ok
      end

      def enough?(debit)
        @profile.candies >= debit
      end
    end
  end
end
