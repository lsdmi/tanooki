# frozen_string_literal: true

require 'test_helper'

module AnnualAwards
  class NewFictionsTest < ActiveSupport::TestCase
    include AnnualAwardsFixtureHelpers

    setup { park_fixture_rows! }

    test 'counts every fiction created in the year, with or without readers' do
      annual_fiction(created_at: kyiv(2026, 1, 10))
      annual_fiction(created_at: kyiv(2026, 9, 10))
      annual_fiction(created_at: kyiv(2025, 12, 31, 23))
      annual_fiction(created_at: kyiv(2026, 3, 1), deleted_at: Time.current)

      result = NewFictions.new(period: Period.new(year: 2026)).call

      assert_equal 2, result.count
    end

    test 'ranks the new fictions by active subscriptions in the year' do
      older = annual_fiction(created_at: kyiv(2026, 1, 10))
      newer = annual_fiction(created_at: kyiv(2026, 9, 10))
      annual_subscriptions(newer, 1)
      annual_subscriptions(older, 3)
      annual_subscriptions(annual_fiction(created_at: kyiv(2025, 6, 1)), 9)

      result = NewFictions.new(period: Period.new(year: 2026)).call

      pairs = result.top.map { |entry| [entry.fiction.id, entry.subscriptions] }

      assert_equal [[older.id, 3], [newer.id, 1]], pairs
    end

    test 'leaves out new fictions with no active subscriptions in the year' do
      fiction = annual_fiction(created_at: kyiv(2026, 4, 1))
      annual_subscriptions(fiction, 2, status: 'dropped')

      assert_empty NewFictions.new(period: Period.new(year: 2026)).call.top
    end

    test 'lists at most the sample size' do
      (NewFictions::SAMPLE + 2).times do |index|
        annual_subscriptions(annual_fiction(created_at: kyiv(2026, 4, 1)), index + 1)
      end

      result = NewFictions.new(period: Period.new(year: 2026)).call

      assert_equal NewFictions::SAMPLE + 2, result.count
      assert_equal NewFictions::SAMPLE, result.top.size
    end
  end
end
