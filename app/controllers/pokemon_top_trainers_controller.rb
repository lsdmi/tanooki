# frozen_string_literal: true

# Lazy-loaded Top Trainers leaderboard for the Studio Pokémons tab.
class PokemonTopTrainersController < ApplicationController
  helper Pokemons::DexHelper

  before_action :authenticate_user!

  def show
    dex_leaderboard = Pokemons::DexLeaderboard.new
    top = Pokemons::DexLeaderboard.top

    render partial: 'pokemon_top_trainers/frame', locals: { top:, dex_leaderboard: }, layout: false
  end
end
