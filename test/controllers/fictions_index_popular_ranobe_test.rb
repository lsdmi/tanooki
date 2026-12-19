# frozen_string_literal: true

require 'test_helper'

class FictionsIndexPopularRanobeTest < ActionDispatch::IntegrationTest
  include FictionPromoRailsHelper

  setup do
    refresh_fictions_for_promo_rails
    Rails.cache.delete(Fictions::IndexShowcase::CACHE_KEY)
  end

  test 'renders the most-read list as a ranked board' do
    expected = Fictions::IndexVariablesManager.most_reads.to_a

    get fictions_path

    assert_select '#fictions-index-popular-ranobe', text: /Популярне\s+ранобе/
    assert_select '[aria-labelledby="fictions-index-popular-ranobe"] [aria-label="Популярне ранобе"] article',
                  count: expected.size
    assert_select '[aria-labelledby="fictions-index-popular-ranobe"] [aria-label="Популярне ранобе"].overflow-x-auto',
                  count: 1
  end

  test 'ranked strip is capped at the configured most-read count' do
    get fictions_path

    assert_select '[aria-labelledby="fictions-index-popular-ranobe"] [aria-label="Популярне ранобе"] article',
                  maximum: Fictions::IndexVariablesManager::MOST_READS_INDEX_CARDS
  end

  test 'ranked strip shows no genre pills under the title' do
    get fictions_path

    assert_select '[aria-labelledby="fictions-index-popular-ranobe"] article .pb-2 a.border.text-xs', count: 0
  end

  test 'header more-link links to the alphabetical catalog' do
    get fictions_path

    assert_select "[aria-labelledby='fictions-index-popular-ranobe'] a[href='#{alphabetical_fictions_path}']",
                  text: /Більше/
  end
end
