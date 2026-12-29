# frozen_string_literal: true

require 'test_helper'

module Scanlators
  class TitleLookupTest < ActiveSupport::TestCase
    test 'finds a team by a partial normalized title' do
      assert_equal [scanlators(:one).id], TitleLookup.new('  On ').call.map(&:id)
    end

    test 'skips a query that is too short' do
      assert_empty TitleLookup.new('я').call
    end

    test 'returns at most five teams' do
      6.times do |index|
        Scanlator.new(title: "Lookup Team #{index}", slug: "lookup-team-#{index}").save!(validate: false)
      end

      assert_equal 5, TitleLookup.new('Lookup Team').call.size
    end
  end
end
