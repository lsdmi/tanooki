# frozen_string_literal: true

require 'test_helper'

class FictionsIndexNewReleasesTest < ActionDispatch::IntegrationTest
  test 'new releases section lists update cards linking to chapters' do
    get fictions_path

    assert_select '#fictions-index-new-releases', text: 'Нові релізи'
    assert_select '[aria-label="Нові релізи"] article', minimum: 1
    assert_select '[aria-label="Нові релізи"] a[href*="/fictions/"]', minimum: 1
  end

  test 'new releases cards name the chapter without linking into it' do
    get fictions_path

    assert_select '[aria-label="Нові релізи"] a[href*="chapters"]', count: 0
    assert_select '[aria-label="Нові релізи"]', text: /Розділ/, minimum: 1
  end

  test 'new releases section uses an update feed beside the hot novelty book wall' do
    get fictions_path

    phone_card = 'section[aria-labelledby="fictions-index-new-releases"] .lg\\:hidden ' \
                 '[aria-label="Нові релізи"].snap-x .snap-start.w-\\[calc\\(\\(100\\%-2rem\\)\\/2\\.6\\)\\]'

    assert_select 'ul[aria-label="Нові релізи"].lg\\:grid-cols-2', 1
    assert_select 'ul[aria-label="Нові релізи"].sm\\:grid-cols-4', 0
    assert_select phone_card, minimum: 1
  end

  test 'new releases phone rail uses cover cards with relative times' do
    get fictions_path

    assert_select 'section[aria-labelledby="fictions-index-new-releases"] .lg\\:hidden article.flex', count: 0
    assert_select 'ul[aria-label="Нові релізи"] time', minimum: 1
    assert_select 'ul[aria-label="Нові релізи"]', text: /тому/, minimum: 1
  end

  test 'new releases sit beside the hot novelty wall without a top rule' do
    get fictions_path

    assert_select 'ul[aria-label="Нові релізи"] .lg\\:w-\\[7\\.5rem\\]', minimum: 1
    assert_select 'ul[aria-label="Гарячі новинки"].lg\\:grid-cols-4', 1
    assert_select '.border-t.border-line.pt-8', count: 0
  end

  test 'new releases column keeps the vertical divider' do
    get fictions_path

    assert_select '.lg\\:border-l.lg\\:border-line', minimum: 1
  end

  test 'new releases section is capped at eight cards' do
    get fictions_path

    assert_select 'ul[aria-label="Нові релізи"] > li', maximum: Fictions::IndexVariablesManager::LATEST_UPDATES_INDEX_CARDS
    assert_equal 8, Fictions::IndexVariablesManager::LATEST_UPDATES_INDEX_CARDS
  end
end
