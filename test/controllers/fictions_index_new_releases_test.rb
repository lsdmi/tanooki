# frozen_string_literal: true

require 'test_helper'

class FictionsIndexNewReleasesTest < ActionDispatch::IntegrationTest
  test 'new releases section lists update cards linking to chapters' do
    get fictions_path

    assert_select '#fictions-index-new-releases', text: 'Нові релізи'
    assert_select '[aria-label="Нові релізи"] article', minimum: 1
    assert_select '[aria-label="Нові релізи"] a[href*="/fictions/"]', minimum: 1
  end

  test 'new releases cards show the title without the chapter' do
    get fictions_path

    assert_select '[aria-label="Нові релізи"] a[href*="chapters"]', count: 0
    assert_select '[aria-label="Нові релізи"]', text: /Розділ/, count: 0
  end

  test 'new releases section uses a matching cover rail' do
    get fictions_path

    phone_card = '[aria-label="Нові релізи"].snap-x .snap-start.w-\\[calc\\(\\(100\\%-2rem\\)\\/2\\.6\\)\\]'

    assert_select 'ul[aria-label="Нові релізи"].lg\\:grid-cols-2', 0
    assert_select '[aria-label="Нові релізи"][data-rail-scroll-target="scroller"]', 1
    assert_select phone_card, minimum: 1
  end

  test 'new releases rail uses cover cards without relative times' do
    get fictions_path

    assert_select 'section[aria-labelledby="fictions-index-new-releases"] article.flex', count: 0
    assert_select 'ul[aria-label="Нові релізи"] time', count: 0
    assert_select 'ul[aria-label="Нові релізи"] article a.line-clamp-2', minimum: 1
  end

  test 'new releases sit above the hot novelty rail without a top rule' do
    get fictions_path

    assert_select 'ul[aria-label="Нові релізи"] .book-object', minimum: 1
    assert_select 'ul[aria-label="Гарячі новинки"] .book-object', minimum: 1
    assert_select '.border-t.border-line.pt-8', count: 0
  end

  test 'new releases no longer keep the vertical divider' do
    get fictions_path

    assert_select '.lg\\:border-l.lg\\:border-line', count: 0
  end

  test 'new releases section is capped at eight cards' do
    get fictions_path

    assert_select 'ul[aria-label="Нові релізи"] > li', maximum: Fictions::IndexVariablesManager::LATEST_UPDATES_INDEX_CARDS
    assert_equal 8, Fictions::IndexVariablesManager::LATEST_UPDATES_INDEX_CARDS
  end
end
