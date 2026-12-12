# frozen_string_literal: true

# Lazy-loaded trainer item bag for the Studio Pokémons tab.
class PokemonBagController < ApplicationController
  helper Pokemons::ItemsHelper, Pokemons::SpriteHelper

  before_action :authenticate_user!

  def show
    items = current_user.trainer_items.where('quantity > 0').order(:item_key).to_a
    pokemons = UserPokemonListQuery.new(current_user).call.load
    lure_types = Pokemons::Habitat.known_type_keys.sort

    render partial: 'pokemon_bag/frame', locals: { items:, pokemons:, lure_types: }, layout: false
  end
end
