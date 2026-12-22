# frozen_string_literal: true

require 'test_helper'

module Pokemons
  class StudioPanesHelperTest < ActionView::TestCase
    include Turbo::FramesHelper
    include StudioPanesHelper

    test 'an open section gets a turbo frame src' do
      render html: pokemon_lazy_frame('pokemon-bag', src: '/pokemon/bag', loaded: true)

      assert_select 'turbo-frame#pokemon-bag[src="/pokemon/bag"][data-lazy-src="/pokemon/bag"]'
      assert_select 'turbo-frame#pokemon-bag[data-lazy-details-target=frame]'
    end

    test 'a closed section keeps lazy-src without src' do
      render html: pokemon_lazy_frame('pokemon-bag', src: '/pokemon/bag')

      assert_select 'turbo-frame#pokemon-bag:not([src])'
      assert_select 'turbo-frame#pokemon-bag[data-lazy-src="/pokemon/bag"]'
    end
  end
end
