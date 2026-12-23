# frozen_string_literal: true

require 'test_helper'

module Pokemons
  class ReleaseTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_one)
      CandyTransaction.where(user: @user).delete_all
      PokemonLineRelease.where(user: @user).delete_all
      @user.trainer_profile.update!(candies: 0, attack_team_ids: nil, defense_team_ids: nil)
      @keep = @user.user_pokemons.first
      @release = @user.user_pokemons.create!(
        pokemon: pokemons(:four), current_level: 8, battle_experience: 0, character: 'brave'
      )
    end

    test 'releases a line for candies' do
      payout = Release.payout_for(@release)
      result = Release.call(@user, user_pokemon_id: @release.id)

      assert result.ok
      assert_nil UserPokemon.find_by(id: @release.id)
      assert_equal payout, @user.trainer_profile.reload.candies
    end

    test 'keeps the released species seen in the dex' do
      Release.call(@user, user_pokemon_id: @release.id)

      assert PokemonEncounter.exists?(user_id: @user.id, pokemon_id: pokemons(:four).id)
      assert PokemonLineRelease.exists?(user_id: @user.id, line_root_id: @release.line_root_id)
      assert_includes Dex.caught_species_ids_for(@user), pokemons(:four).id
    end

    test 'refuses the last pokemon' do
      @user.user_pokemons.where.not(id: @keep.id).delete_all

      result = Release.call(@user, user_pokemon_id: @keep.id)

      assert_not result.ok
      assert_equal I18n.t('pokemons.release.last'), result.alert
    end

    test 'refuses a second payout for the same line this season' do
      assert Release.call(@user, user_pokemon_id: @release.id).ok
      again = @user.user_pokemons.create!(
        pokemon: pokemons(:four), current_level: 10, battle_experience: 0, character: 'brave'
      )

      result = Release.call(@user, user_pokemon_id: again.id)

      assert_not result.ok
      assert_equal I18n.t('pokemons.release.already'), result.alert
    end

    test 'payout scales with rarity and level and never pays zero' do
      @release.update!(current_level: 1)
      low = Release.payout_for(@release)
      @release.update!(current_level: 8)
      high = Release.payout_for(@release)

      assert_operator low, :>=, Balance::RELEASE_BASE
      assert_operator high, :>, low
      assert_operator high, :<=, Balance::RELEASE_CANDY_CAP
    end
  end
end
