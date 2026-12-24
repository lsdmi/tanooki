# frozen_string_literal: true

# Lazy arena card for the Studio Pokémons tab, so the party can render first.
class PokemonLeaderboardController < ApplicationController
  helper Pokemons::DexHelper, Pokemons::SpriteHelper, Pokemons::StatsHelper

  before_action :authenticate_user!

  def show
    tab = Pokemons::StudioTab.new(current_user)
    render partial: 'pokemon_leaderboard/frame', locals: { pokemon_show: tab }, layout: false
  end
end
