# frozen_string_literal: true

require 'test_helper'
require_relative '../services/scanlators/merge_fixture'

class ScanlatorDuplicateDismissalTest < ActiveSupport::TestCase
  include Scanlators::MergeFixture

  test 'stores each pair once, smaller id first' do
    third = build_team('dismiss-third')
    ScanlatorDuplicateDismissal.dismiss([scanlators(:two), scanlators(:one), third], user: users(:user_one))
    ScanlatorDuplicateDismissal.dismiss([scanlators(:one), scanlators(:two)], user: users(:user_two))

    pairs = ScanlatorDuplicateDismissal.order(:scanlator_id, :other_scanlator_id)
                                       .pluck(:scanlator_id, :other_scanlator_id)

    assert_equal [[1, 2], [1, third.id], [2, third.id]], pairs
    assert_equal users(:user_one), ScanlatorDuplicateDismissal.find_by(scanlator_id: 1, other_scanlator_id: 2).user
  end
end
