# frozen_string_literal: true

require 'test_helper'

module Pokemons
  class RaidBadgeHelperTest < ActionView::TestCase
    include RaidBadgeHelper

    test 'the deed follows the stored tier and declines the boss name' do
      zapdos = Pokemon.new(slug: 'zapdos', name: 'Запдос')
      articuno = Pokemon.new(slug: 'artikuno', name: 'Артікуно')

      assert_equal 'Переміг Запдоса', raid_victory_badge(PokemonRaidBadge.new(pokemon: zapdos, tier: 'strike'))
      assert_equal 'Ударив Запдоса', raid_victory_badge(PokemonRaidBadge.new(pokemon: zapdos, tier: 'hit'))
      assert_equal 'Вистояв проти Артікуно',
                   raid_victory_badge(PokemonRaidBadge.new(pokemon: articuno, tier: 'join'))
    end

    test 'a costume boss uses its own accusative name' do
      pikachu = Pokemon.new(slug: 'pikachu-rockstar', name: 'Пікачу рок-зірка')

      assert_equal 'Ударив Пікачу рок-зірку',
                   raid_victory_badge(PokemonRaidBadge.new(pokemon: pikachu, tier: 'hit'))
    end
  end
end
