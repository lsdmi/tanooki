# frozen_string_literal: true

require 'test_helper'

class PokemonShopControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    Pokemons::Items::Shop.reload!
    @user = users(:user_one)
    @price = Pokemons::Items::Shop.price_for('incense')
    @user.trainer_profile.update!(candies: @price)
    TrainerItem.where(user: @user).delete_all
    sign_in @user
  end

  test 'show renders shop listings in the turbo frame' do
    get pokemon_shop_path

    assert_response :success
    assert_select 'turbo-frame#pokemon-shop'
    assert_select 'button', text: /Купити/
  end

  test 'create buys an item and returns to studio' do
    assert_difference -> { TrainerItem.where(user: @user, item_key: 'incense').count }, 1 do
      post pokemon_shop_path, params: { item_key: 'incense' }
    end

    assert_redirected_to studio_index_path(tab: 'pokemons', open: 'inventory')
    assert_equal 0, @user.trainer_profile.reload.candies
  end
end
