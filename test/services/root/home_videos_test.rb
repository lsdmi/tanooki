# frozen_string_literal: true

require 'test_helper'

module Root
  class HomeVideosTest < ActiveSupport::TestCase
    setup do
      Rails.cache.delete(HomeVideos::CACHE_KEY)
      Rails.cache.delete('home_videos/v1')
    end

    test 'returns latest videos ordered by published_at descending regardless of views' do
      youtube_videos(:one).update!(published_at: 3.days.ago, views: 1000, description: 'Old high-view video.')
      youtube_videos(:two).update!(published_at: 1.day.ago, views: 10, description: 'Newest low-view video.')
      youtube_videos(:three).update!(published_at: 2.days.ago, views: 50, description: 'Second newest video.')
      youtube_videos(:four).update!(published_at: 4.days.ago, views: 500, description: 'Oldest video.')

      videos = HomeVideos.call

      assert_equal %i[two three one four].map { |key| youtube_videos(key).id }, videos.map(&:id)
    end

    test 'includes older videos when fewer than limit exist in the last month' do
      youtube_videos(:three).update!(
        published_at: 2.months.ago,
        views: 50,
        description: 'Video three for home padding.'
      )
      youtube_videos(:four).update!(
        published_at: 3.months.ago,
        views: 40,
        description: 'Video four for home padding.'
      )
      Rails.cache.delete(HomeVideos::CACHE_KEY)

      videos = HomeVideos.call
      expected = %i[one two three four].map { |key| youtube_videos(key).id }

      assert_equal expected, videos.map(&:id)
    end

    test 'backfills when a cached video was soft-deleted' do
      (Root::TalesHelper::MIXED_FEED_LIMIT - YoutubeVideo.count).times do |i|
        create_video(slug: "home-videos-extra-#{i}", published_at: (i + 1).days.ago)
      end
      filler = create_video(slug: 'home-videos-filler', published_at: 2.months.ago)

      HomeVideos.call
      cached = Rails.cache.read(HomeVideos::CACHE_KEY)

      assert_equal(
        [Root::TalesHelper::MIXED_FEED_LIMIT, false],
        [cached.size, cached.include?(filler.id)]
      )

      YoutubeVideo.find(cached.last).destroy
      videos = HomeVideos.call

      assert_equal(
        [Root::TalesHelper::MIXED_FEED_LIMIT, true, true],
        [videos.size, videos.map(&:id).include?(filler.id), videos.none?(&:deleted?)]
      )
    end

    private

    def create_video(slug:, published_at:)
      YoutubeVideo.create!(
        slug:, video_id: slug, title: slug, tags: 'filler', views: 1,
        youtube_channel: youtube_channels(:one), published_at:,
        thumbnail: "https://example.com/videos/#{slug}.jpg",
        description: 'Extra video for home-section backfill.'
      )
    end
  end
end
