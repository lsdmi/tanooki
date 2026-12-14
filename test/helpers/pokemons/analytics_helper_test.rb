# frozen_string_literal: true

require 'test_helper'

module Pokemons
  class AnalyticsHelperTest < ActionView::TestCase
    include AnalyticsHelper

    test 'renders a hidden marker per event' do
      html = pokemon_analytics_markers(
        [{ 'event' => 'pokemon_studio_opened', 'params' => {} },
         { 'event' => 'pokemon_caught', 'params' => { 'shiny' => true } }]
      )

      assert_includes html, 'data-pokemon-analytics-event="pokemon_studio_opened"'
      assert_includes html, 'data-pokemon-analytics-event="pokemon_caught"'
      assert_includes html, 'shiny'
    end

    test 'blank events render nothing' do
      assert_nil pokemon_analytics_markers([])
      assert_nil pokemon_analytics_markers(nil)
    end
  end
end
