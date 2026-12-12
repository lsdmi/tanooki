# frozen_string_literal: true

require 'test_helper'

module Studio
  class TeamsFilterTest < ActiveSupport::TestCase
    test 'filters by query matching title' do
      scope = Scanlator.all
      team = Scanlator.first

      assert_includes TeamsFilter.new(scope, q: team.title[0..3]).call, team
      assert_empty TeamsFilter.new(scope, q: 'nonexistent-xyz-999').call
    end

    test 'preserves url_params and sorts by fictions count' do
      filter = TeamsFilter.new(Scanlator.all, sort: 'fictions', q: 'abc')
      counts = filter.call.pluck(:fictions_count)

      assert_equal({ q: 'abc', sort: 'fictions' }, filter.url_params)
      assert_equal counts.sort.reverse, counts
    end
  end
end
