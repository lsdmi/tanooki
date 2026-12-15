# frozen_string_literal: true

module Pokemons
  class Dex
    # Shared, rarely changing Pokédex catalog lookups (ids, types, evolution parents).
    module CatalogCache
      CATALOG_CACHE_TTL = 12.hours
      TYPES_CACHE_TTL = 12.hours
      EVOLUTIONS_CACHE_TTL = 12.hours

      def cached_catalog_ids
        Rails.cache.fetch(catalog_ids_cache_key, expires_in: CATALOG_CACHE_TTL) do
          catalog_scope.order(:dex_id).pluck(:id)
        end
      end

      def catalog_ids_cache_key
        stamp = Pokemon.maximum(:updated_at).to_i
        "pokemons/dex/catalog_ids/v1/#{stamp}-#{Pokemon.count}/excl-#{DEX_EXCLUDED_IDS.join('-')}"
      end

      def cached_types
        Rails.cache.fetch(types_cache_key, expires_in: TYPES_CACHE_TTL) do
          PokemonType.order(:key).to_a
        end
      end

      def types_cache_key
        stamp = PokemonType.maximum(:updated_at).to_i
        "pokemons/dex/types/v1/#{stamp}-#{PokemonType.count}"
      end

      def cached_evolution_parents
        Rails.cache.fetch(evolution_parents_cache_key, expires_in: EVOLUTIONS_CACHE_TTL) do
          PokemonEvolution.pluck(:to_id, :from_id).to_h
        end
      end

      def evolution_parents_cache_key
        stamp = PokemonEvolution.maximum(:updated_at).to_i
        "pokemons/dex/evolution_parents/v1/#{stamp}-#{PokemonEvolution.count}"
      end
    end
  end
end
