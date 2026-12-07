# frozen_string_literal: true

require 'test_helper'

module AnnualAwards
  class NewFictionsTest < ActiveSupport::TestCase
    include AnnualAwardsFixtureHelpers

    setup { park_fixture_rows! }

    test 'counts fictions created in the year and lists the newest first' do
      older = annual_fiction(created_at: kyiv(2026, 1, 10))
      newer = annual_fiction(created_at: kyiv(2026, 9, 10))
      annual_fiction(created_at: kyiv(2025, 12, 31, 23))
      annual_fiction(created_at: kyiv(2026, 3, 1), deleted_at: Time.current)

      result = NewFictions.new(period: Period.new(year: 2026)).call

      assert_equal 2, result.count
      assert_equal [newer.id, older.id], result.latest.map(&:id)
    end

    test 'lists at most the sample size' do
      (NewFictions::SAMPLE + 2).times { annual_fiction(created_at: kyiv(2026, 4, 1)) }

      result = NewFictions.new(period: Period.new(year: 2026)).call

      assert_equal NewFictions::SAMPLE + 2, result.count
      assert_equal NewFictions::SAMPLE, result.latest.size
    end
  end
end
