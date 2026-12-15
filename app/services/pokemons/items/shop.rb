# frozen_string_literal: true

module Pokemons
  module Items
    # Studio candy shop: prices from +config/pokemon_shop.yml+, stock from +Catalog+.
    class Shop
      CONFIG_PATH = Rails.root.join('config/pokemon_shop.yml')

      def self.config
        mtime = CONFIG_PATH.mtime
        if @config_mtime != mtime
          @config = YAML.safe_load_file(CONFIG_PATH).to_h
          @config_mtime = mtime
        end
        @config
      end

      def self.reload!
        @config_mtime = nil
        config
      end

      def self.prices
        config.fetch('prices').transform_keys(&:to_s).transform_values(&:to_i)
      end

      def self.price_for(item_key)
        prices[item_key.to_s]
      end

      def self.sells?(item_key)
        key = item_key.to_s
        prices.key?(key) && Catalog.known?(key)
      end

      def self.listings
        prices.keys.select { |key| Catalog.known?(key) }.map do |key|
          { item_key: key, price: prices.fetch(key) }
        end
      end
    end
  end
end
