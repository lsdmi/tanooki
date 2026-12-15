# frozen_string_literal: true

# Releases a Pokémon line for candies from the Studio details card.
class PokemonReleasesController < ApplicationController
  include Pokemons::GameActions

  helper Pokemons::DexHelper, Pokemons::StatsHelper, Pokemons::SpriteHelper

  before_action :authenticate_user!
  pokemon_rate_limit to: 10, only: :create

  def create
    result = Pokemons::Release.call(current_user, user_pokemon_id: params.expect(:user_pokemon_id))
    if result.ok
      redirect_to studio_index_path(tab: 'pokemons', pane: 'party'), notice: result.notice
    else
      redirect_to studio_index_path(tab: 'pokemons', pane: 'party'), alert: result.alert
    end
  end
end
