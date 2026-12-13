# frozen_string_literal: true

require 'test_helper'

class RobotsTxtTest < ActionDispatch::IntegrationTest
  test 'filtered alphabetical catalog is disallowed for crawlers' do
    get '/robots.txt'

    assert_response :success
    assert_includes response.body.lines.map(&:strip), 'Disallow: /fictions/alphabetical?*'
  end

  test 'search and mcp stay disallowed' do
    get '/robots.txt'

    assert_includes response.body.lines.map(&:strip), 'Disallow: /search'
    assert_includes response.body.lines.map(&:strip), 'Disallow: /mcp'
  end
end
