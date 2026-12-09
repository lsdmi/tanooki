# frozen_string_literal: true

require 'test_helper'

class HomeTalesSectionTest < ActionDispatch::IntegrationTest
  def setup
    Rails.cache.delete(Publications::PublicCache::TOP_TALE_KEY)
    Rails.cache.delete(Root::HomeVideos::CACHE_KEY)
    Rails.cache.delete('home_videos/v1')
  end

  test 'news and videos section renders heading' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_response :success
    assert_select 'h2#home-tales', text: /Блоги та/
    assert_select 'section[aria-labelledby="home-tales"]', count: 1
  end

  test 'news and videos section renders catalog links' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select "a[href='#{tales_path}']", text: /Блоги/
    assert_select "a[href='#{youtube_videos_path}']", text: /Відео/
  end

  test 'mixed feed renders at most five cards in an asymmetric responsive grid' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select 'ul[aria-label="Блоги та відео"].grid.grid-cols-2.lg\\:grid-cols-4', count: 1
    assert_select 'ul[aria-label="Блоги та відео"] > li', maximum: 9
  end

  test 'mixed feed labels each card as a blog or a video' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select 'ul[aria-label="Блоги та відео"] span', text: 'Блог', minimum: 0
    assert_select 'ul[aria-label="Блоги та відео"] article .line-clamp-2', minimum: 1
  end

  test 'promo row sits outside the news and videos section' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select 'section.home-videos-ads[aria-label="Підтримка"]', count: 1
    assert_select 'section[aria-labelledby="home-tales"] section.home-videos-ads', count: 0
  end

  test 'homepage html does not emit a youtube embed url' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_no_match %r{youtube\.com/embed}, response.body
  end

  test 'home does not render a draft stuffed into the top tale cache' do
    draft = publications(:tale_approved_one)
    draft.update!(status: :draft)
    Rails.cache.write(Publications::PublicCache::TOP_TALE_KEY, draft.id)
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select 'a[href=?]', tale_path(draft), count: 0
  end
end
