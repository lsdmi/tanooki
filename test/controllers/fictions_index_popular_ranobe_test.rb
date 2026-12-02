# frozen_string_literal: true

require 'test_helper'

class FictionsIndexPopularRanobeTest < ActionDispatch::IntegrationTest
  test 'renders the most-read list as a ranked horizontal strip' do
    expected = Fictions::IndexVariablesManager.most_reads.to_a

    get fictions_path

    assert_select '#fictions-index-popular-ranobe', text: /Популярне\s+ранобе/
    assert_select '[aria-labelledby="fictions-index-popular-ranobe"] [aria-label="Популярне ранобе"] article',
                  count: expected.size
    assert_select '[aria-labelledby="fictions-index-popular-ranobe"] article > a > span', text: '1', count: 1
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

  test 'header more-link keeps its label for assistive tech' do
    get fictions_path

    assert_select "[aria-labelledby='fictions-index-popular-ranobe'] a[href='#{alphabetical_fictions_path}'] .sr-only",
                  text: /Більше/
  end
end
