# frozen_string_literal: true

require 'test_helper'

module About
  class PlatformStatsTest < ActiveSupport::TestCase
    test 'counts fictions, released chapters and teams' do
      stats = PlatformStats.call

      assert_equal Fiction.count, stats[:fictions]
      assert_equal Chapter.released.count, stats[:chapters]
      assert_equal Scanlator.count, stats[:teams]
    end

    test 'caches the numbers for an hour' do
      Rails.cache.stub(:fetch, ->(*_args, **_opts, &_block) { { fictions: 1, chapters: 2, teams: 3 } }) do
        assert_equal({ fictions: 1, chapters: 2, teams: 3 }, PlatformStats.call)
      end
    end
  end
end
