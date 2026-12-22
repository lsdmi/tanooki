# frozen_string_literal: true

# Starts a raid strike and returns to Studio with the damage notice.
class PokemonRaidAttacksController < ApplicationController
  before_action :authenticate_user!

  rate_limit to: 5, within: 1.minute, by: -> { current_user.id }, name: 'pokemon-raid-attack', only: :create,
             with: lambda {
               redirect_to studio_index_path(tab: 'pokemons'), alert: t('pokemons.alerts.rate_limited')
             }

  def create
    result = Pokemons::Raids::Attack.call(current_user)
    if result.ok?
      redirect_to studio_index_path(tab: 'pokemons'),
                  notice: t('pokemons.raid.struck', damage: result.attack.damage)
    else
      redirect_to studio_index_path(tab: 'pokemons'), alert: t("pokemons.alerts.raid_#{result.error}")
    end
  end
end
