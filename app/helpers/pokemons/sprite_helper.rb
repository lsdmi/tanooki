# frozen_string_literal: true

module Pokemons
  # Species sprites (animated GIFs) with their own width and height, so the slot keeps its size while the image loads.
  # Lazy unless the caller says otherwise. +shiny:+ adds the hue-shift filter and a sparkle frame around the image.
  module SpriteHelper
    def pokemon_sprite_tag(pokemon, alt: pokemon.name, shiny: false, **)
      return unless pokemon.sprite.attached?

      render Pokemons::SpriteComponent.new(pokemon:, alt:, shiny:, **)
    end
  end
end
