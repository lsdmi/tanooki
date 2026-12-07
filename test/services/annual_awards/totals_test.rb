# frozen_string_literal: true

require 'test_helper'

module AnnualAwards
  class TotalsTest < ActiveSupport::TestCase
    include AnnualAwardsFixtureHelpers

    setup { park_fixture_rows! }

    test 'counts chapters, new fictions, thanks, and reviews for fictions that are not merged or license-hidden' do
      visible = annual_fiction(created_at: kyiv(2026, 2, 1))
      annual_fiction(created_at: kyiv(2026, 3, 1), content_rating: :eighteen)
      hidden = annual_fiction(created_at: kyiv(2026, 3, 1), hidden: true)
      moment = kyiv(2026, 5, 1)

      first = annual_chapter(visible, created_at: moment, published_at: moment)
      second = annual_chapter(visible, created_at: moment, published_at: moment)
      annual_chapter(hidden, created_at: moment, published_at: moment)

      annual_thank(first, user: users(:user_one), created_at: moment)
      annual_thank(second, user: users(:user_two), created_at: moment)
      annual_thank(second, user: users(:user_one), created_at: kyiv(2025, 6, 1))
      annual_review(visible, created_at: moment)

      totals = Totals.new(period: Period.new(year: 2026), now: kyiv(2026, 12, 7)).call

      assert_equal({ chapters_count: 2, new_fictions_count: 2, thanks_count: 2, reviews_count: 1 }, totals.to_h)
    end
  end
end
