# frozen_string_literal: true

require 'test_helper'

module Pokemons
  class DexTest < ActiveSupport::TestCase
    include MemoryCacheHelper
    include RaidHelpers

    setup do
      @user = users(:user_one)
      UserPokemon.where(user: @user).delete_all
    end

    test 'completion starts at zero caught' do
      completion = Dex.completion(@user)

      assert_equal 0, completion.caught
      assert_equal 0, completion.seen
      assert_equal Dex.catalog_scope.count, completion.total
    end

    test 'owning a stage counts it and its ancestors' do
      UserPokemon.create!(user: @user, pokemon: pokemons(:two), character: :brave)
      completion = Dex.completion(@user)

      assert_equal 2, completion.caught
      assert_equal 2, completion.seen
    end

    test 'an encounter counts as seen and leaves caught unchanged' do
      PokemonEncounter.roll!(pokemon: pokemons(:four), user: @user)

      completion = Dex.completion(@user)

      assert_equal 0, completion.caught
      assert_equal 1, completion.seen
    end

    test 'releasing a line keeps the species caught' do
      record = UserPokemon.create!(user: @user, pokemon: pokemons(:four), character: :brave, current_level: 8)
      UserPokemon.create!(user: @user, pokemon: pokemons(:one), character: :brave)
      Pokemons::Release.call(@user, user_pokemon_id: record.id)

      completion = Dex.completion(@user)

      assert_equal 2, completion.caught
      assert_includes Dex.caught_species_ids_for(@user), pokemons(:four).id
    end

    test 'extra raid forms stay out of the total' do
      pokemons(:five).update!(raid_only: true)
      PokemonEncounter.roll!(pokemon: pokemons(:five), user: @user)

      completion = Dex.completion(@user)

      assert_equal Dex.catalog_scope.count, completion.total
      assert_equal 0, completion.seen
      assert_not_includes Dex.catalog_scope, pokemons(:five)
    end

    test 'a raid strike counts the legend as seen' do
      legend = create_raid_boss(dex_id: 145)
      raid = PokemonRaid.create!(pokemon: legend, starts_at: 1.day.ago, ends_at: 6.days.from_now, hp_total: 20_000)
      PokemonRaidAttack.create!(pokemon_raid: raid, user: @user, damage: 10, seed: 1,
                                attacker_team: [], defender_team: [], events: [])

      completion = Dex.completion(@user)

      assert_equal 0, completion.caught
      assert_equal 1, completion.seen
    end

    test 'a beaten legend counts as caught' do
      legend = create_raid_boss(dex_id: 145)
      raid = PokemonRaid.create!(pokemon: legend, starts_at: 1.day.ago, ends_at: 6.days.from_now, hp_total: 20_000)
      PokemonRaidBadge.create!(user: @user, pokemon: legend, pokemon_raid: raid, tier: 'join',
                               created_at: Time.current)

      completion = Dex.completion(@user)

      assert_equal 1, completion.caught
      assert_equal 1, completion.seen
    end

    test 'evolution parents are cached across builds' do
      with_memory_cache do
        Rails.cache.clear
        parents = Dex.cached_evolution_parents

        assert_equal parents, Rails.cache.read(Dex.evolution_parents_cache_key)
        Rails.cache.write(Dex.evolution_parents_cache_key, { pokemons(:two).id => pokemons(:one).id })

        assert_equal({ pokemons(:two).id => pokemons(:one).id }, Dex.cached_evolution_parents)
      end
    end
  end
end
