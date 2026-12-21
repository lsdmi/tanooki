# frozen_string_literal: true

require 'test_helper'

class FictionsIndexFanfictionsTest < ActionDispatch::IntegrationTest
  setup do
    @genre = genres(:fanfiction)
    @older = fictions(:one)
    @newer = fictions(:two)
    [@older, @newer].each do |fiction|
      fiction.genres << @genre unless fiction.genres.exists?(@genre.id)
    end
    Rails.cache.delete(Fictions::IndexVariablesManager.fanfiction_ids_cache_key)
  end

  test 'renders fanfictions after originals when both are present' do
    original = genres(:original)
    [@older, @newer].each do |fiction|
      fiction.genres << original unless fiction.genres.exists?(original.id)
    end
    Rails.cache.delete(Fictions::IndexVariablesManager.originals_ids_cache_key)

    get fictions_path

    assert_operator response.body.index('fictions-index-fanfictions'),
                    :>,
                    response.body.index('fictions-index-originals')
  end

  test 'header names fanfiction and links to the genre hub' do
    get fictions_path

    assert_select '#fictions-index-fanfictions', text: 'Фанфіки'
    assert_select "[aria-labelledby='fictions-index-fanfictions'] a[href='#{fiction_genre_fictions_path(Genre::FANFICTION_SLUG)}']",
                  text: /Більше/
  end

  test 'renders a scrolling rail without rank pills' do
    get fictions_path

    grid = '[aria-labelledby="fictions-index-fanfictions"] [aria-label="Фанфіки"]'

    assert_select "#{grid} article", count: 2
    assert_select "#{grid}.snap-x", count: 1
    assert_select "#{grid}.overflow-x-auto", count: 1
  end

  test 'strip is capped at the configured fanfiction count' do
    get fictions_path

    assert_select '[aria-labelledby="fictions-index-fanfictions"] [aria-label="Фанфіки"] article',
                  maximum: Fictions::IndexVariablesManager::FANFICTION_INDEX_CARDS
  end

  test 'fanfiction rail has arrows and no rank pills' do
    get fictions_path

    assert_select '[aria-labelledby="fictions-index-fanfictions"] [data-controller="rail-scroll"]', count: 1
    assert_select '[aria-labelledby="fictions-index-fanfictions"] article span', text: '1', count: 0
  end

  test 'fanfiction cards are standing books with the title below the cover' do
    get fictions_path

    assert_select '[aria-labelledby="fictions-index-fanfictions"] .book-object', minimum: 1
    assert_select '[aria-labelledby="fictions-index-fanfictions"] .aspect-\\[3\\/4\\]', minimum: 1
    assert_select '[aria-labelledby="fictions-index-fanfictions"] article a.line-clamp-2', minimum: 1
  end

  test 'fanfiction covers omit the title veil on the book' do
    get fictions_path

    assert_select '[aria-labelledby="fictions-index-fanfictions"] .fictions-catalog-cover-overlay', count: 0
    assert_select '[aria-labelledby="fictions-index-fanfictions"] article a.line-clamp-2', minimum: 1
  end

  test 'section lead names the fanfiction idea' do
    get fictions_path

    assert_select '[aria-labelledby="fictions-index-fanfictions"] p',
                  text: 'Улюблені всесвіти — інші ракурси, нові пари та сміливі «а що як»'
  end

  test 'cards show the title without a scanlator credit or genre pills' do
    get fictions_path

    creator = scanlators(:one)

    assert_select "[aria-labelledby='fictions-index-fanfictions'] a[href='#{scanlator_path(creator)}']",
                  count: 0
    assert_select '[aria-labelledby="fictions-index-fanfictions"] article .pb-2 a.border', count: 0
  end

  test 'orders fanfictions by latest released chapter in the strip' do
    get fictions_path

    titles = css_select('[aria-labelledby="fictions-index-fanfictions"] article a.line-clamp-2')
             .map { |node| node.text.strip }

    assert_equal [@newer.title, @older.title], titles
  end

  test 'hides the section when no fanfiction fictions exist' do
    FictionGenre.where(genre_id: @genre.id).delete_all
    Rails.cache.delete(Fictions::IndexVariablesManager.fanfiction_ids_cache_key)

    get fictions_path

    assert_select '#fictions-index-fanfictions', count: 0
    assert_select '[aria-label="Далі фанфіки"]', count: 0
  end
end
