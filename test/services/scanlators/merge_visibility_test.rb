# frozen_string_literal: true

require 'test_helper'
require_relative 'merge_fixture'

module Scanlators
  class MergeVisibilityTest < ActiveSupport::TestCase
    include MergeFixture

    setup do
      @admin = users(:user_one)
      @member = users(:user_two)
      @source = build_team('visible-source', title: 'Visible Source')
      @target = build_team('visible-target', title: 'Visible Target')
      add_member(@source, @member)
      Search::OverlayDirectory.clear!
    end

    teardown { Search::OverlayDirectory.clear! }

    test 'a merged team disappears from live team lookups' do
      Merge.call(source: @source, target: @target, admin: @admin)

      assert_nil Scanlator.find_by(id: @source.id)
      assert_not_includes @member.reload.scanlators.map(&:id), @source.id
    end

    test 'a merged team disappears from the search overlay and the sitemap' do
      Merge.call(source: @source, target: @target, admin: @admin)
      Search::OverlayDirectory.clear!

      assert_not_includes Search::OverlayDirectory.current.scanlators.map(&:id), @source.id
      assert_not_includes sitemap_slugs, @source.slug
      assert_includes sitemap_slugs, @target.slug
    end

    private

    def sitemap_slugs
      Sitemaps::EntryBuilder.new({ host: 'example.com' }).to_a.filter_map do |entry|
        entry[:loc][%r{/scanlators/([^/?]+)\z}, 1]
      end
    end
  end
end
