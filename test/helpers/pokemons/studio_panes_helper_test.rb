# frozen_string_literal: true

require 'test_helper'

module Pokemons
  class StudioPanesHelperTest < ActionView::TestCase
    include Turbo::FramesHelper
    include StudioPanesHelper

    test 'active pane gets a turbo frame src' do
      render html: pokemon_pane_frame('pokemon-bag', src: '/pokemon/bag', pane: 'inventory', pane_id: 'inventory')

      assert_select 'turbo-frame#pokemon-bag[src="/pokemon/bag"][data-pane=inventory][data-lazy-src="/pokemon/bag"]'
      assert_select 'turbo-frame#pokemon-bag[data-tabs-target=lazyFrame]'
    end

    test 'inactive pane keeps lazy-src without src' do
      render html: pokemon_pane_frame('pokemon-dex', src: '/pokemon/dex', pane: 'arena', pane_id: 'dex')

      assert_select 'turbo-frame#pokemon-dex:not([src])'
      assert_select 'turbo-frame#pokemon-dex[data-lazy-src="/pokemon/dex"][data-pane=dex]'
    end
  end
end
