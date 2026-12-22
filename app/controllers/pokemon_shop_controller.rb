# frozen_string_literal: true

# Lazy shop frame and candy purchases for the Studio inventory fold.
class PokemonShopController < ApplicationController
  include Pokemons::GameActions

  helper Pokemons::ItemsHelper

  before_action :authenticate_user!
  pokemon_rate_limit to: 20, only: :create

  def show
    listings = Pokemons::Items::Shop.listings
    candies = current_user.trainer_profile.candies
    render partial: 'pokemon_shop/frame', locals: { listings:, candies: }, layout: false
  end

  def create
    notice = Pokemons::Items::Buy.call(current_user, item_key: params.expect(:item_key))
    flash_opts = notice ? { notice: } : { alert: t('pokemons.shop.unavailable') }
    redirect_to studio_index_path(tab: 'pokemons', open: 'inventory'), **flash_opts
  end
end
