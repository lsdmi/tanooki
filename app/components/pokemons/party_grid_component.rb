# frozen_string_literal: true

module Pokemons
  # Folded party dock and the full roster grid. Team picking stays on the parent list.
  class PartyGridComponent < ViewComponent::Base
    TILE = 'pokemon-dock-tile flex size-12 items-center justify-center border border-line bg-main ' \
           'hover:border-line-strong focus:outline-none focus-visible:ring-2 focus-visible:ring-brand ' \
           'aria-pressed:border-brand aria-pressed:bg-brand-subtle aria-pressed:ring-2 ' \
           'aria-pressed:ring-brand sm:size-16'
    GRID_TILE = 'pokemon-dock-tile group flex aspect-square w-full items-center justify-center border border-line ' \
                'bg-main hover:border-line-strong hover:bg-surface focus:outline-none focus-visible:ring-2 ' \
                'focus-visible:ring-brand aria-pressed:border-brand aria-pressed:bg-brand-subtle ' \
                'aria-pressed:ring-2 aria-pressed:ring-brand'

    def initialize(pokemons:, selected_pokemon:)
      super()
      @pokemons = pokemons
      @selected_pokemon = selected_pokemon
    end

    private

    attr_reader :pokemons, :selected_pokemon

    def stack
      @stack ||= [selected_pokemon, *pokemons].compact.uniq.first(10)
    end

    def fanned
      stack.first(5)
    end

    def selected?(user_pokemon)
      selected_pokemon&.id == user_pokemon.id
    end

    def tile_data(user_pokemon)
      {
        turbo_stream: '', 'turbo-method': :post,
        pokemon_image_click_target: 'button',
        pokemon_team_target: 'partyButton',
        pokemon_team_id_param: user_pokemon.id,
        action: 'pokemon-image-click#select pokemon-team#assignPokemon'
      }
    end
  end
end
