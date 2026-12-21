# frozen_string_literal: true

require 'test_helper'

class HomeRecentlyUpdatedTest < ActionDispatch::IntegrationTest
  test 'recently updated section shows update cards under popular' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select '#home-recently-updated', text: 'Нові релізи'
    assert_select '[aria-label="Нові релізи"] article', minimum: 1
    assert_select '[aria-label="Нові релізи"] a[href*="/fictions/"]', minimum: 1
  end

  test 'recently updated cards link to the fiction rather than a chapter' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select '[aria-label="Нові релізи"] a[href*="chapters"]', count: 0
    assert_select '[aria-label="Нові релізи"]', text: /Розділ/, count: 0
  end

  test 'section more link renders its default label as readable utf-8' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_match 'Більше', response.body
    assert_no_match(/\uFFFD/, response.body)
  end

  test 'recently updated section uses a 6-col mobile and 8-col desktop grid' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select 'ul[aria-label="Нові релізи"].grid.grid-cols-6.lg\\:grid-cols-8', minimum: 1
  end

  test 'recently updated section hides cards past eight on mobile' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select 'ul[aria-label="Нові релізи"] > li.max-sm\\:hidden',
                  minimum: 0,
                  maximum: Fictions::IndexVariablesManager::LATEST_UPDATES_HOME_LIMIT - 8
  end
end
