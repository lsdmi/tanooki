# frozen_string_literal: true

require 'test_helper'

class FictionsIndexHotNoveltyTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test 'hot novelty section shows a 4-column grid on desktop and a slider below lg' do
    get fictions_path

    phone_rail = 'section[aria-labelledby="fictions-index-hot-novelty"] .lg\\:hidden [data-controller="rail-scroll"]'

    assert_select '#fictions-index-hot-novelty', text: 'Гарячі новинки'
    assert_select 'ul[aria-label="Гарячі новинки"].lg\\:grid-cols-4 li .book-object', minimum: 1
    assert_select phone_rail, count: 1
  end

  test 'hot novelty skips the small-screen four-column grid' do
    get fictions_path

    assert_select 'ul[aria-label="Гарячі новинки"].sm\\:grid-cols-4', count: 0
  end

  test 'hot novelty keeps the compact slider cards' do
    get fictions_path

    card = '[aria-label="Гарячі новинки"].snap-x.gap-4 .snap-start.w-\\[calc\\(\\(100\\%-2rem\\)\\/2\\.6\\)\\]'

    assert_select card, minimum: 1
    assert_select '[aria-label="Гарячі новинки"].snap-x.gap-5', count: 0
    assert_select 'section[aria-labelledby="fictions-index-hot-novelty"] .book-object', minimum: 1
  end

  test 'catalog covers omit age ribbons' do
    get fictions_path

    badge = '.from-rose-600\\/80, .from-amber-600\\/80'

    assert_select badge, count: 0
  end

  test 'hot novelty stays a book wall while new releases use update rows' do
    get fictions_path

    assert_select 'section[aria-labelledby="fictions-index-hot-novelty"] .book-object', minimum: 1
    assert_select 'section[aria-labelledby="fictions-index-hot-novelty"] .aspect-\\[3\\/4\\]', minimum: 1
    assert_select 'ul[aria-label="Гарячі новинки"] time', count: 0
  end

  test 'new releases keep covers and relative times beside the hot novelty wall' do
    get fictions_path

    assert_select 'section[aria-labelledby="fictions-index-new-releases"] .book-object', minimum: 1
    assert_select 'section[aria-labelledby="fictions-index-new-releases"] .aspect-\\[3\\/4\\]', minimum: 1
    assert_select 'ul[aria-label="Нові релізи"] time', minimum: 1
  end

  test 'hot novelty omits decorative image roles' do
    get fictions_path

    assert_select 'section[aria-labelledby="fictions-index-hot-novelty"] span[role="img"]', count: 0
  end

  test 'an empty showcase and hot novelty say the filter removed them' do
    sign_in users(:user_one)
    empty = ->(**) { [] }

    Fictions::IndexVariablesManager.stub(:showcase, empty) do
      Fictions::IndexVariablesManager.stub(:popular_novelty, empty) do
        get fictions_path
      end
    end

    assert_select 'section[aria-label="Вітрина творів"]', count: 0
    assert_select 'section[aria-labelledby="fictions-index-hot-novelty"] p', text: I18n.t('content_filters.empty')
  end

  test 'the fictions index says some results are hidden without summing the rails' do
    sign_in users(:user_one)

    get fictions_path

    assert_includes response.body, I18n.t('content_filters.some_hidden')
    assert_no_match(/Приховано \d+ за вашими налаштуваннями/, response.body)
  end

  test 'an empty popular ranobe row says the filter removed it' do
    sign_in users(:user_one)

    Fictions::IndexVariablesManager.stub(:most_reads, ->(**) { [] }) do
      get fictions_path
    end

    assert_select 'section[aria-labelledby="fictions-index-popular-ranobe"] p', text: I18n.t('content_filters.empty')
  end

  test 'hot novelty section is capped at twelve cards' do
    get fictions_path

    assert_select 'ul[aria-label="Гарячі новинки"] > li', maximum: 12
  end

  test 'hot novelty looks past the badge pool so the twelve-card rail can fill' do
    assert_operator Fictions::IndexVariablesManager::POPULAR_NOVELTY_RECENT_POOL, :>,
                    Fictions::IndexVariablesManager::CANDIDATE_POOL
    assert_includes Fictions::IndexVariablesManager::POPULAR_NOVELTY_IDS_CACHE_KEY,
                    Fictions::IndexVariablesManager::POPULAR_NOVELTY_RECENT_POOL.to_s
  end

  test 'cover strip does not preload genres or ratings it never renders' do
    get fictions_path

    assert_response :success

    loaded = Fictions::IndexVariablesManager.popular_novelty.to_a.flat_map do |fiction|
      [fiction.association(:genres).loaded?, fiction.association(:fiction_ratings).loaded?]
    end

    assert_equal [], loaded.uniq - [false]
  end

  test 'hot novelty header links to the catalog without a query' do
    get fictions_path

    assert_select "section[aria-labelledby='fictions-index-hot-novelty'] a[href='#{alphabetical_fictions_path}']",
                  text: /Сховище/
  end

  test 'picker variant keeps the featured card partial on turbo stream replace' do
    get details_fiction_url(fictions(:two), variant: 'hot_novelty', format: :turbo_stream)

    assert_response :success
    assert_select 'turbo-stream[action="replace"][target="fiction_details"]', count: 1
    assert_match 'Розділи', response.body
  end

  test 'details without a variant keeps the legacy details partial' do
    get details_fiction_url(fictions(:two), format: :turbo_stream)

    assert_response :success
    assert_match 'Читати', response.body
  end
end
