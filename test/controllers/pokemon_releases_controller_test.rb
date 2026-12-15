# frozen_string_literal: true

require 'test_helper'

class PokemonReleasesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:user_one)
    PokemonLineRelease.where(user: @user).delete_all
    @keep = @user.user_pokemons.first
    @release = @user.user_pokemons.create!(
      pokemon: pokemons(:four), current_level: 8, battle_experience: 0, character: 'brave'
    )
    sign_in @user
  end

  test 'create releases the line and returns to studio' do
    assert_difference -> { @user.user_pokemons.count }, -1 do
      post pokemon_releases_path, params: { user_pokemon_id: @release.id }
    end

    assert_redirected_to studio_index_path(tab: 'pokemons', pane: 'party')
  end

  test 'create keeps another pokemon in the party' do
    post pokemon_releases_path, params: { user_pokemon_id: @release.id }

    assert UserPokemon.exists?(@keep.id)
    assert_nil UserPokemon.find_by(id: @release.id)
  end
end
