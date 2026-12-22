# frozen_string_literal: true

require 'test_helper'

class PokemonDexControllerTest < ActionDispatch::IntegrationTest
  test 'the old dex page redirects to the studio pokemon tab' do
    get '/pokemon/dex'

    assert_redirected_to '/studio/pokemons'
  end
end
