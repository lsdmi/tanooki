# frozen_string_literal: true

require 'test_helper'

class FictionsIndexNewReleasesTest < ActionDispatch::IntegrationTest
  test 'new releases section lists update cards linking to chapters' do
    get fictions_path

    assert_select '#fictions-index-new-releases', text: 'Нові релізи'
    assert_select '[aria-label="Нові релізи"] article', minimum: 1
    assert_select '[aria-label="Нові релізи"] a[href*="chapters"]', minimum: 1
  end

  test 'new releases section uses four columns on desktop and a slider below sm' do
    get fictions_path

    assert_select 'ul[aria-label="Нові релізи"].sm\\:grid-cols-4', 1
    assert_select 'ul[aria-label="Нові релізи"].sm\\:grid-cols-3', 0
    assert_select '[aria-label="Нові релізи"].snap-x .snap-start', minimum: 1
  end

  test 'new releases section is capped at eight cards' do
    get fictions_path

    assert_select 'ul[aria-label="Нові релізи"] > li', maximum: Fictions::IndexVariablesManager::LATEST_UPDATES_INDEX_CARDS
    assert_equal 8, Fictions::IndexVariablesManager::LATEST_UPDATES_INDEX_CARDS
  end
end
