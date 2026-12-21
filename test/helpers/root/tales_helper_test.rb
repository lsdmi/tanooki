# frozen_string_literal: true

require 'test_helper'

module Root
  class TalesHelperTest < ActionView::TestCase
    include TalesHelper

    Item = Struct.new(:id, :published_at, :created_at, keyword_init: true)

    test 'home_mixed_media_feed merges tales and videos newest first and respects limit' do
      top = Item.new(id: 1, published_at: 1.hour.ago, created_at: 2.days.ago)
      older_tale = Item.new(id: 2, published_at: 3.hours.ago, created_at: 3.days.ago)
      video = Item.new(id: 10, published_at: 2.hours.ago, created_at: 2.days.ago)

      feed = home_mixed_media_feed(top, [top, older_tale], [video], limit: 2)

      assert_equal %i[tale video], feed.pluck(:kind)
      assert_equal([1, 10], feed.map { |entry| entry[:record].id })
    end

    test 'home_mixed_media_feed deduplicates tales and handles empty inputs' do
      tale = Item.new(id: 1, published_at: nil, created_at: 1.day.ago)

      assert_equal 1, home_mixed_media_feed(tale, [tale], nil).size
      assert_empty home_mixed_media_feed(nil, nil, nil)
    end

    test 'media rail peeks the next landscape card below the large grid' do
      assert_includes home_media_rail_item_class, 'w-[calc((100%-0.875rem)/1.35)]'
      assert_includes home_media_rail_item_class, 'sm:w-[calc((100%-1.75rem)/2.25)]'
      assert_includes home_media_rail_scroller_class, 'overflow-x-auto'
    end

    test 'media rail becomes a four-column grid from lg' do
      assert_includes home_media_rail_scroller_class, 'lg:grid-cols-4'
      assert_includes home_media_rail_item_class, 'lg:w-auto'
    end

    test 'home_mixed_media_feed fills all twelve slots with newer tales instead of older videos' do
      tales = (1..12).map { |i| Item.new(id: i, published_at: i.hours.ago, created_at: i.hours.ago) }
      old_videos = (1..4).map { |i| Item.new(id: 100 + i, published_at: i.days.ago, created_at: i.days.ago) }

      feed = home_mixed_media_feed(tales.first, tales.drop(1), old_videos)

      assert_equal 12, feed.size
      assert_equal [:tale], feed.pluck(:kind).uniq
    end
  end
end
