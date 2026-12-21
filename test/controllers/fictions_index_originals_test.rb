# frozen_string_literal: true

require 'test_helper'

class FictionsIndexOriginalsTest < ActionDispatch::IntegrationTest
  setup do
    @genre = genres(:original)
    @older = fictions(:one)
    @newer = fictions(:two)
    [@older, @newer].each do |fiction|
      fiction.genres << @genre unless fiction.genres.exists?(@genre.id)
    end
    Rails.cache.delete(Fictions::IndexVariablesManager.originals_ids_cache_key)
  end

  test 'renders originals after popular ranobe' do
    get fictions_path

    assert_operator response.body.index('fictions-index-originals'),
                    :>,
                    response.body.index('fictions-index-popular-ranobe')
  end

  test 'section sits on the content rail like the other catalog blocks' do
    get fictions_path

    assert_select 'section.mb-8[aria-labelledby="fictions-index-originals"]', count: 1
    assert_select 'section.home-stitched-band[aria-labelledby="fictions-index-originals"]', count: 0
    assert_select '[aria-labelledby="fictions-index-originals"] [style*="59 130 246"]', count: 0
  end

  test 'originals drop the old amber wash' do
    get fictions_path

    assert_select '[aria-labelledby="fictions-index-originals"] [style*="250 204 21"]', count: 0
  end

  test 'header copy names Ukrainian authors' do
    get fictions_path

    assert_select '#fictions-index-originals', text: /Українські\s+автори/
    assert_select '#fictions-index-originals span', text: 'автори'
    assert_select '[aria-labelledby="fictions-index-originals"] p',
                  text: 'Вигадки, що зродилися тут-таки, на Баці'
  end

  test 'more link points at the original genre' do
    get fictions_path

    assert_select "[aria-labelledby='fictions-index-originals'] a[href='#{fiction_genre_fictions_path(Genre::ORIGINAL_SLUG)}']",
                  text: /Більше/
  end

  test 'lists every original under a quiet section header' do
    get fictions_path

    assert_select '[aria-labelledby="fictions-index-originals"] [aria-label="Українські автори"] article',
                  count: 2
    assert_select '[aria-labelledby="fictions-index-originals"] header svg[aria-label="Українське"]', count: 0
    assert_select '[aria-labelledby="fictions-index-originals"] h2#fictions-index-originals', text: 'Українські автори'
  end

  test 'each card renders a tactile book cover thumbnail' do
    get fictions_path

    assert_select '[aria-labelledby="fictions-index-originals"] article .book-object a.book-object-cover', count: 2
    assert_select '[aria-labelledby="fictions-index-originals"] article.group', count: 2
    assert_select '[aria-labelledby="fictions-index-originals"] article img[alt=?]', @newer.title
  end

  test 'cards credit the scanlator' do
    get fictions_path

    creator = scanlators(:one)

    assert_select "[aria-labelledby='fictions-index-originals'] a[href='#{scanlator_path(creator)}']",
                  text: creator.title
  end

  test 'cards omit the rating and view stat overlays' do
    get fictions_path

    assert_select '[aria-labelledby="fictions-index-originals"] article .bg-black\\/40', count: 0
  end

  test 'orders originals by latest released chapter' do
    expected = Fictions::IndexVariablesManager.originals.to_a

    assert_equal [@newer.id, @older.id], expected.map(&:id)

    get fictions_path

    titles = css_select('[aria-labelledby="fictions-index-originals"] article a.line-clamp-2').map(&:text)

    assert_equal expected.map(&:title), titles
  end

  test 'hides the section when no original fictions exist' do
    FictionGenre.where(genre_id: @genre.id).delete_all
    Rails.cache.delete(Fictions::IndexVariablesManager.originals_ids_cache_key)

    get fictions_path

    assert_select '#fictions-index-originals', count: 0
  end

  test 'strip is capped at the configured originals count' do
    get fictions_path

    assert_select '[aria-labelledby="fictions-index-originals"] [aria-label="Українські автори"] article',
                  maximum: Fictions::IndexVariablesManager::ORIGINALS_INDEX_CARDS
  end

  test 'originals scroll on every screen instead of wrapping every cover' do
    get fictions_path

    rail = '[aria-labelledby="fictions-index-originals"] [aria-label="Українські автори"]'

    assert_select "#{rail}.overflow-x-auto", count: 1
    assert_select "#{rail}.lg\\:grid", count: 0
    assert_select "#{rail} .lg\\:w-\\[9\\.5rem\\]", minimum: 1
  end

  test 'originals expose rail arrows' do
    get fictions_path

    assert_select '[aria-labelledby="fictions-index-originals"] [data-controller="rail-scroll"]', count: 1
  end
end
