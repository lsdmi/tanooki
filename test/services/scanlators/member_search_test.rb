# frozen_string_literal: true

require 'test_helper'

module Scanlators
  class MemberSearchTest < ActiveSupport::TestCase
    test 'returns matching users by name' do
      results = MemberSearch.call(query: 'Two')

      assert_includes results.pluck(:text), users(:user_two).name
      assert_not_includes results.pluck(:text), users(:user_one).name
    end

    test 'blank query returns a short list' do
      results = MemberSearch.call(query: '  ')

      assert_operator results.size, :<=, MemberSearch::LIMIT
      assert_includes results.pluck(:value), users(:user_one).id.to_s
    end
  end
end
