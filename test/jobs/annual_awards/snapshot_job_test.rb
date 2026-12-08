# frozen_string_literal: true

require 'test_helper'

module AnnualAwards
  class SnapshotJobTest < ActiveSupport::TestCase
    include AnnualAwardsFixtureHelpers

    setup { park_fixture_rows! }

    test 'freezes the year that just closed, on the first run of the new year' do
      travel_to kyiv(2027, 1, 1, 0, 5) do
        SnapshotJob.perform_now
      end

      assert AnnualAwardSnapshot.exists?(year: 2026)
    end

    test 'snapshots the last closed year, never the running one' do
      travel_to kyiv(2026, 6, 1) do
        SnapshotJob.perform_now
      end

      assert AnnualAwardSnapshot.exists?(year: 2025)
      assert_not AnnualAwardSnapshot.exists?(year: 2026)
    end
  end
end
