# frozen_string_literal: true

module Pokemons
  # Caught-species completion for one trainer. Raid-only bosses stay out of the total.
  class Dex
    extend CatalogCache

    Completion = Data.define(:caught, :total)

    # Caught species (owned stage + evolution ancestors) over the dex catalog.
    def self.completion(user)
      caught = caught_species_ids_for(user)
      total = catalog_scope.count
      Completion.new(caught: catalog_scope.where(id: caught.to_a).count, total:)
    end

    def self.catalog_scope
      Pokemon.where(raid_only: false)
    end

    def self.caught_species_ids_for(user)
      owned_ids = UserPokemon.where(user_id: user.id).pluck(:pokemon_id)
      return Set.new if owned_ids.empty?

      with_evolution_ancestors(owned_ids)
    end

    def self.with_evolution_ancestors(owned_ids)
      parent_of = cached_evolution_parents
      ids = Set.new(owned_ids)
      owned_ids.each do |species_id|
        current = species_id
        while (parent = parent_of[current])
          ids << parent
          current = parent
        end
      end
      ids
    end
    private_class_method :with_evolution_ancestors
  end
end
