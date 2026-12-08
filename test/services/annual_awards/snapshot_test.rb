# frozen_string_literal: true

require 'test_helper'

module AnnualAwards
  class SnapshotTest < ActiveSupport::TestCase
    include AnnualAwardsFixtureHelpers

    setup { park_fixture_rows! }

    test 'freezes a closed year, and later calls return the same row without the new data' do
      fiction = annual_fiction(created_at: kyiv(2026, 2, 1))
      annual_subscriptions(fiction, 3)
      now = kyiv(2027, 1, 1, 0, 5)
      first = Snapshot.take!(year: 2026, now:)

      annual_subscriptions(fiction, 10)
      second = Snapshot.take!(year: 2026, now:)

      assert_equal first.id, second.id
      assert_equal first.payload, second.reload.payload
    end

    test 'refuses a year that has not closed yet' do
      assert_raises(ArgumentError) { Snapshot.take!(year: 2026, now: kyiv(2026, 12, 7)) }
    end

    test 'stores the awards in the payload' do
      team = annual_scanlator
      fiction = annual_fiction(created_at: kyiv(2026, 2, 1))
      moment = kyiv(2026, 5, 1)
      annual_chapter(fiction, created_at: moment, published_at: moment, scanlators: [team])
      annual_subscriptions(fiction, 3)

      payload = Snapshot.take!(year: 2026, now: kyiv(2027, 1, 1, 0, 5)).payload

      assert_equal 2026, payload['year']
      assert_equal([team.title], payload['team_leaders'].pluck('title'))
      assert_equal([[fiction.id, 3]], payload['fiction_leaders'].map { |entry| [entry['id'], entry['subscriptions']] })
    end
  end
end
