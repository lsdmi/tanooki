# frozen_string_literal: true

require 'test_helper'

module AnnualAwards
  class PageTest < ActiveSupport::TestCase
    include AnnualAwardsFixtureHelpers

    setup { park_fixture_rows! }

    test 'returns nil for a year that is not a number' do
      assert_nil Page.call(year: 'abc', now: kyiv(2027, 6, 1))
    end

    test 'returns nil for a future year' do
      assert_nil Page.call(year: '2027', now: kyiv(2026, 12, 7))
    end

    test 'returns nil for the open year, which has no page yet' do
      assert_nil Page.call(year: '2026', now: kyiv(2026, 12, 7))
    end

    test 'serves a closed year and takes its snapshot on the first request' do
      now = kyiv(2027, 2, 1)

      payload = nil
      assert_difference('AnnualAwardSnapshot.count', 1) { payload = Page.call(year: '2026', now:) }
      assert_equal 2026, payload['year']
    end

    test 'keeps serving the frozen payload after the data changes' do
      now = kyiv(2027, 2, 1)
      fiction = annual_fiction(created_at: kyiv(2026, 2, 1))
      annual_subscriptions(fiction, 3)
      before = Page.call(year: '2026', now:)

      annual_subscriptions(fiction, 10)

      assert_equal before, Page.call(year: '2026', now:)
    end
  end
end
