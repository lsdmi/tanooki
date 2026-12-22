# frozen_string_literal: true

require 'test_helper'

module Pokemons
  class DexTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_one)
      UserPokemon.where(user: @user).delete_all
    end

    test 'completion starts at zero caught' do
      completion = Dex.completion(@user)

      assert_equal 0, completion.caught
      assert_equal Dex.catalog_scope.count, completion.total
    end

    test 'owning a stage counts it and its ancestors' do
      UserPokemon.create!(user: @user, pokemon: pokemons(:two), character: :brave)
      completion = Dex.completion(@user)

      assert_equal 2, completion.caught
    end

    test 'raid-only bosses stay out of the total' do
      pokemons(:five).update!(raid_only: true)

      assert_equal Dex.catalog_scope.count, Dex.completion(@user).total
      assert_not_includes Dex.catalog_scope, pokemons(:five)
    end

    test 'evolution parents are cached across builds' do
      Rails.cache = ActiveSupport::Cache.lookup_store(:memory_store)
      Rails.cache.clear
      parents = Dex.cached_evolution_parents

      assert_equal parents, Rails.cache.read(Dex.evolution_parents_cache_key)
      Rails.cache.write(Dex.evolution_parents_cache_key, { pokemons(:two).id => pokemons(:one).id })

      assert_equal({ pokemons(:two).id => pokemons(:one).id }, Dex.cached_evolution_parents)
    end
  end
end
