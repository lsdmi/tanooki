# frozen_string_literal: true

module Pokemons
  module Items
    # Spends candies for one shop item and grants it to the bag under the profile lock.
    # Returns a notice string, or nil when the purchase cannot complete.
    class Buy
      def self.call(user, item_key:)
        new(user).call(item_key:)
      end

      def initialize(user)
        @user = user
        @profile = user.trainer_profile
      end

      def call(item_key:)
        key = item_key.to_s
        return unless Shop.sells?(key)

        price = Shop.price_for(key)
        @profile.with_lock do
          return unless Candies::Spend.call(@user, amount: price, reason: 'shop', profile: @profile)

          Grant.call(@user, item_key: key)
          I18n.t('pokemons.shop.bought', name: I18n.t("pokemons.items.names.#{key}"), count: price)
        end
      end
    end
  end
end
