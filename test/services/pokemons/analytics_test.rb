# frozen_string_literal: true

require 'test_helper'

module Pokemons
  class AnalyticsTest < ActiveSupport::TestCase
    setup { Analytics::Buffer.reset }

    test 'drain returns recorded events and clears the buffer' do
      Analytics.record('pokemon_caught', shiny: true)
      Analytics.record('pokemon_quest_completed', quest_key: 'train')

      assert_equal [
        { 'event' => 'pokemon_caught', 'params' => { 'shiny' => true } },
        { 'event' => 'pokemon_quest_completed', 'params' => { 'quest_key' => 'train' } }
      ], Analytics.drain
      assert_empty Analytics.drain
    end

    test 'stash and take move events across a redirect via the session' do
      session = {}
      Analytics.record('pokemon_guest_signup', shiny: false)
      Analytics.stash!(session)

      assert_equal [
        { 'event' => 'pokemon_guest_signup', 'params' => { 'shiny' => false } }
      ], Analytics.take!(session)
      assert_nil session[Analytics::SESSION_KEY]
    end
  end
end
