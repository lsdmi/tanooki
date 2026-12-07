# frozen_string_literal: true

require 'test_helper'

module AnnualAwards
  class TopFictionsByActiveSubscriptionsTest < ActiveSupport::TestCase
    include AnnualAwardsFixtureHelpers

    setup { park_fixture_rows! }

    test 'ranks fictions by active subscriptions opened in the year' do
      leader = annual_fiction(created_at: kyiv(2026, 2, 1))
      annual_subscriptions(leader, 5)

      entries = call

      assert_equal([[leader.id, 5]], entries.map { |e| [e.fiction.id, e.subscriptions] })
    end

    test 'counts only active subscriptions opened inside the year' do
      fiction = annual_fiction(created_at: kyiv(2025, 1, 1))
      annual_subscriptions(fiction, 3)
      annual_subscriptions(fiction, 4, status: 'postponed')
      annual_subscriptions(fiction, 6, created_at: kyiv(2025, 12, 31, 23))
      annual_subscriptions(fiction, 7, created_at: kyiv(2027, 1, 1))

      assert_equal [3], call.map(&:subscriptions)
    end

    test 'breaks ties in favour of the older fiction' do
      newer = annual_fiction(created_at: kyiv(2026, 2, 1))
      older = annual_fiction(created_at: kyiv(2025, 6, 1))
      annual_subscriptions(newer, 2)
      annual_subscriptions(older, 2)

      assert_equal([older.id, newer.id], call.map { |e| e.fiction.id })
    end

    test 'keeps 18+ fictions in the ranking, because the page blurs their covers' do
      adult = annual_fiction(content_rating: :eighteen)
      annual_subscriptions(adult, 9)

      assert_equal([adult.id], call.map { |e| e.fiction.id })
    end

    private

    def call
      TopFictionsByActiveSubscriptions.new(period: Period.new(year: 2026)).call
    end
  end
end
