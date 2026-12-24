# frozen_string_literal: true

# Lazy last-battle card for the Studio Pokémons tab.
class PokemonHistoryController < ApplicationController
  helper Pokemons::DexHelper, Pokemons::SpriteHelper

  before_action :authenticate_user!

  def show
    render partial: 'pokemon_history/frame', locals: { battle_history: current_user.latest_battle }, layout: false
  end
end
