# frozen_string_literal: true

require 'test_helper'

module AnnualAwards
  class VisibleFictionsTest < ActiveSupport::TestCase
    include AnnualAwardsFixtureHelpers

    setup { park_fixture_rows! }

    test 'leaves out fictions that are merged, license-hidden, or deleted' do
      plain = annual_fiction
      merged = annual_fiction(merged_into: plain)
      hidden = annual_fiction(hidden: true)
      deleted = annual_fiction(deleted_at: Time.current)

      visible = VisibleFictions.relation.pluck(:id)

      assert_equal [plain.id], visible
      [merged, hidden, deleted].each { |fiction| assert_not_includes visible, fiction.id }
    end

    test 'keeps 18+ fictions, because the page blurs their covers instead of hiding them' do
      adult = annual_fiction(content_rating: :eighteen)

      assert_includes VisibleFictions.relation.pluck(:id), adult.id
    end
  end
end
