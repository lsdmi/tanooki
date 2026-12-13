# frozen_string_literal: true

require 'test_helper'

class SearchRedirectTest < ActionDispatch::IntegrationTest
  test 'redirects bare /search to alphabetical fictions catalog with 301' do
    get '/search'

    assert_response :moved_permanently
    assert_redirected_to '/fictions/alphabetical'
  end

  test 'redirects /search with search[] terms to alphabetical fictions catalog with q' do
    get '/search', params: { search: %w[монолог травниці] }

    expected = "/fictions/alphabetical?q=#{CGI.escape('монолог травниці')}"

    assert_response :moved_permanently
    assert_redirected_to expected
  end

  test 'tales supports q and tag filters' do
    get tales_path(q: 'test', tag: 'news')

    assert_response :success
  end

  test 'watch supports tag and channel filters' do
    get youtube_videos_path(tag: 'anime', channel: 'Test')

    assert_response :success
  end
end
