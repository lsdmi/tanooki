# frozen_string_literal: true

require 'test_helper'
require_relative 'merge_fixture'

module Scanlators
  class ExactTitleMatchTest < ActiveSupport::TestCase
    include MergeFixture

    test 'matches a normalized title' do
      assert_equal [scanlators(:one).id], ExactTitleMatch.new(title: 'o n e!').call.map(&:id)
    end

    test 'ignores a soft-deleted team' do
      team = build_team('gone-team', title: 'Зникла команда')

      team.destroy!

      assert_empty ExactTitleMatch.new(title: 'Зникла команда').call
    end

    test 'excludes the team being edited' do
      assert_empty ExactTitleMatch.new(title: 'One', except: scanlators(:one)).call
    end

    test 'returns nothing for a blank title' do
      assert_empty ExactTitleMatch.new(title: '—').call
    end
  end
end
