# frozen_string_literal: true

require 'test_helper'

module Search
  class OverlayDirectoryTest < ActiveSupport::TestCase
    setup { Search::OverlayDirectory.clear! }
    teardown { Search::OverlayDirectory.clear! }

    test 'caches the directory snapshot in memory across calls without re-querying' do
      first = Search::OverlayDirectory.current
      queries = 0
      sub = ActiveSupport::Notifications.subscribe('sql.active_record') do |*, payload|
        queries += 1 unless payload[:name] == 'SCHEMA' || payload[:cached]
      end

      second = Search::OverlayDirectory.current

      assert_equal first, second
      assert_equal 0, queries
    ensure
      ActiveSupport::Notifications.unsubscribe(sub) if sub
    end

    test 'scanlator and tale entries expose slug as to_param' do
      snapshot = Search::OverlayDirectory.current

      snapshot.scanlators.each do |entry|
        assert_equal entry.slug, entry.to_param if entry.slug.present?
      end
      snapshot.tales.each do |entry|
        assert_equal entry.slug, entry.to_param if entry.slug.present?
      end
    end
  end
end
