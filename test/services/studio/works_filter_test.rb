# frozen_string_literal: true

require 'test_helper'

module Studio
  class WorksFilterTest < ActiveSupport::TestCase
    test 'filters by title query and completion status' do
      scope = Fiction.all
      filter = WorksFilter.new(scope, q: fictions(:one).title.first(4), status: 'active', sort: 'newest')

      assert_includes filter.call, fictions(:one)
      assert_equal 'active', filter.status
      assert_equal 'newest', filter.sort
    end

    test 'falls back to defaults for unknown status and sort' do
      filter = WorksFilter.new(Fiction.all, status: 'bogus', sort: 'bogus')

      assert_equal 'all', filter.status
      assert_equal 'title', filter.sort
    end

    test 'counts split active and finished works' do
      counts = WorksFilter.new(Fiction.all).counts

      assert_equal counts[:active] + counts[:finished], counts[:all]
    end
  end
end
