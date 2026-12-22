# frozen_string_literal: true

# Starts an unranked friendly challenge against the trainer whose profile was opened.
class PokemonChallengesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_defender
  rate_limit to: 5, within: 1.minute, by: -> { current_user.id }, name: 'pokemon-friendly-challenge', only: :create,
             with: lambda {
               redirect_to profile_path(params[:id]), alert: t('pokemons.alerts.rate_limited')
             }

  def create
    result = Pokemons::FriendlyChallenge.call(current_user, @defender)
    if result.ok?
      redirect_to pokemon_battle_path(result.battle)
    else
      redirect_to profile_path(@defender.sqid), alert: t("pokemons.alerts.challenge_#{result.error}")
    end
  end

  private

  def set_defender
    decoded = Sqids.new.decode(params[:id].to_s).first
    @defender = User.find_by(id: decoded)
    return if @defender

    redirect_to root_path
  end
end
