# frozen_string_literal: true

require 'test_helper'

class ScanlatorsShowCatalogTest < ActionDispatch::IntegrationTest
  test 'show renders works catalog chrome' do
    scanlator = scanlators(:one)
    get scanlator_path(scanlator)

    assert_response :success
    assert_kind_of Scanlators::ShowPresenter, assigns(:scanlator_stats)
    assert_select "##{Scanlators::WorksCatalogHelper::WORKS_FRAME_ID}"
  end

  test 'show renders avatar alt without banner strip' do
    scanlator = scanlators(:one)
    get scanlator_path(scanlator)

    assert_select '.scanlator-show__banner', count: 0
    assert_select 'img[alt=?]', scanlator.title
    assert_select 'header .home-medallion.size-20.md\\:size-28'
  end

  test 'show does not render member avatars in the header' do
    get scanlator_path(scanlators(:one))

    assert_select 'ul[aria-label="Учасники"]', count: 0
    assert_select 'p', text: 'Посилання', count: 0
  end

  test 'show stats include chapter count and rating' do
    get scanlator_path(scanlators(:one))

    assert_includes response.body, 'Розділів'
    assert_includes response.body, '4.5'
  end

  test 'show stats grow and title spacing tightens on large screens' do
    get scanlator_path(scanlators(:one))

    assert_select 'ul[aria-label="Статистика команди"].text-xs.md\\:text-sm'
    assert_select 'header .gap-1\\.5.md\\:gap-2'
  end

  test 'show defaults works sort to popularity' do
    get scanlator_path(scanlators(:one))

    assert_select '#scanlator-sort-button', text: /Популярні/
  end

  test 'show filters works by search query' do
    get scanlator_path(scanlators(:one), q: 'Test Fiction')

    assert_includes assigns(:fictions).map(&:title), 'Test Fiction'
  end

  test 'show search with no matches returns an empty works list' do
    get scanlator_path(scanlators(:one), q: 'zzzz-no-match')

    assert_empty assigns(:fictions)
  end

  test 'show has no list view toggle' do
    get scanlator_path(scanlators(:one))

    assert_select 'a[aria-label="Списком"]', count: 0
    assert_select 'a[aria-label="Сіткою"]', count: 0
  end

  test 'show works turbo frame returns catalog partial' do
    get scanlator_path(scanlators(:one)),
        headers: { 'Turbo-Frame' => Scanlators::WorksCatalogHelper::WORKS_FRAME_ID }

    assert_select "turbo-frame##{Scanlators::WorksCatalogHelper::WORKS_FRAME_ID}"
    assert_select 'input[name=q]'
  end
end
