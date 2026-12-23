# frozen_string_literal: true

module Pokemons
  # Lifetime dex progress for one trainer. The five Gen 1 legends count; extra raid forms do not.
  class Dex
    extend CatalogCache

    Completion = Data.define(:caught, :seen, :total)
    LEGEND_SLUGS = %w[artikuno zapdos moltres miutu miu].freeze

    # Caught species ever held (current stage, ancestors, released lines, beaten legends) and species ever met.
    def self.completion(user)
      caught_ids = caught_species_ids_for(user)
      seen_ids = seen_species_ids_for(user, caught_ids)
      Completion.new(
        caught: catalog_count(caught_ids),
        seen: catalog_count(seen_ids),
        total: catalog_scope.count
      )
    end

    def self.catalog_scope
      Pokemon.where(raid_only: false).or(Pokemon.where(slug: LEGEND_SLUGS))
    end

    def self.caught_species_ids_for(user)
      owned_ids = UserPokemon.where(user_id: user.id).pluck(:pokemon_id)
      with_evolution_ancestors(owned_ids + encounter_species_ids(user, status: 'caught') +
                               encounter_species_ids(user, source: 'release') +
                               PokemonRaidBadge.where(user_id: user.id).pluck(:pokemon_id))
    end

    def self.seen_species_ids_for(user, caught_ids)
      encountered_ids = PokemonEncounter.where(user_id: user.id).distinct.pluck(:pokemon_id)
      caught_ids | Set.new(encountered_ids) | Set.new(raid_species_ids_for(user))
    end
    private_class_method :seen_species_ids_for

    def self.raid_species_ids_for(user)
      PokemonRaid.joins(:raid_attacks).where(raid_attacks: { user_id: user.id }).distinct.pluck(:pokemon_id)
    end
    private_class_method :raid_species_ids_for

    def self.with_evolution_ancestors(species_ids)
      parent_of = cached_evolution_parents
      ids = Set.new(species_ids)
      species_ids.each do |species_id|
        current = species_id
        while (parent = parent_of[current])
          ids << parent
          current = parent
        end
      end
      ids
    end
    private_class_method :with_evolution_ancestors

    def self.catalog_count(ids)
      return 0 if ids.empty?

      catalog_scope.where(id: ids.to_a).count
    end
    private_class_method :catalog_count

    def self.encounter_species_ids(user, **filters)
      PokemonEncounter.where(user_id: user.id, **filters).distinct.pluck(:pokemon_id)
    end
    private_class_method :encounter_species_ids
  end
end
