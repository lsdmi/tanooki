# frozen_string_literal: true

module Pokemons
  class Dex
    # Evolution parents change rarely; completion walks them for every owned line.
    module CatalogCache
      EVOLUTIONS_CACHE_TTL = 12.hours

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
