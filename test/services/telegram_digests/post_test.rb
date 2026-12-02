# frozen_string_literal: true

require 'test_helper'

module TelegramDigests
  class PostTest < ActiveSupport::TestCase
    test 'call dispatches known digests' do
      called = nil
      WeeklyStats.stub(:call, -> { called = :weekly_stats }) do
        Post.call('weekly_stats')
      end

      assert_equal :weekly_stats, called
    end

    test 'call raises for unknown digests' do
      assert_raises(ArgumentError) { Post.call('nope') }
    end
  end
end
