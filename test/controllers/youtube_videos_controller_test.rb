# frozen_string_literal: true

require 'test_helper'

class YoutubeVideosControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @youtube_video = youtube_videos(:one)
  end

  test 'should get show' do
    get youtube_video_path(@youtube_video)

    assert_response :success
    assert_equal ['one'], assigns(:video_tags)
  end

  test 'show renders sidebar ad slot' do
    Search::TagCounts.stub(:call, {}) do
      get youtube_video_path(@youtube_video)
    end

    assert_response :success
    assert_select '.youtube-show__ad', count: 1
  end

  test 'show loads up to three related videos from the same channel' do
    Search::TagCounts.stub(:call, {}) do
      get youtube_video_path(@youtube_video)
    end

    assert_response :success
    assert_equal 3, assigns(:more_videos).size
    assert_select '.youtube-show__related-item', count: 3
  end

  test 'show renders ad slot before related videos' do
    Search::TagCounts.stub(:call, {}) do
      get youtube_video_path(@youtube_video)
    end

    sidebar_html = css_select('.youtube-show__sidebar').first.to_html
    related_pos = sidebar_html.index('youtube-show__related')
    ad_pos = sidebar_html.index('youtube-show__ad')

    assert related_pos, 'expected related section'
    assert ad_pos, 'expected ad slot wrapper'
    assert_operator ad_pos, :<, related_pos, 'ad slot should appear before related videos'
  end

  test 'show loads three related videos in development preview' do
    Rails.stub(:env, ActiveSupport::StringInquirer.new('development')) do
      Search::TagCounts.stub(:call, {}) do
        get youtube_video_path(@youtube_video)
      end

      assert_response :success
      assert_equal 3, assigns(:more_videos).size
      assert_select '.youtube-show__related-item', count: 3
    end
  end

  test 'show renders adsense slot preview in development' do
    Rails.stub(:env, ActiveSupport::StringInquirer.new('development')) do
      Search::TagCounts.stub(:call, {}) do
        get youtube_video_path(@youtube_video)
      end

      assert_response :success
      assert_select '.youtube-show__ad ' \
                    "#adsense-slot-youtube_video-#{@youtube_video.id}.reader-ad-slot--preview", count: 1
    end
  end

  test 'show returns not found for missing video' do
    get youtube_video_path('missing-video-slug')

    assert_response :not_found
  end
end
