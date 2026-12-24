# frozen_string_literal: true

require 'test_helper'

module Pokemons
  class SpriteComponentTest < ViewComponentTestCase
    setup do
      @pokemon = pokemons(:one)
      @pokemon.sprite.blob.update!(metadata: { 'width' => 96, 'height' => 80, 'analyzed' => true })
    end

    test 'renders the lazy sprite at its stored size' do
      render_inline(SpriteComponent.new(pokemon: @pokemon, class: 'size-9'))

      assert_selector 'img.size-9[loading=lazy][width="96"][height="80"]'
    end
  end
end
