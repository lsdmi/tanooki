# frozen_string_literal: true

module Pokemons
  # Profile copy for a raid badge. The stored name is nominative; the deed needs the accusative.
  module RaidBadgeHelper
    def raid_victory_badge(badge)
      pokemon = badge.pokemon
      name = t("pokemons.raid.badge_names.#{pokemon.slug}", default: pokemon.name)
      t("pokemons.raid.badges.#{badge.tier}", name:)
    end
  end
end
