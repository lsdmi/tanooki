# frozen_string_literal: true

require 'test_helper'

class FictionsIndexShowcasePoolTest < ActionDispatch::IntegrationTest
  setup do
    Rails.cache.delete(Fictions::IndexShowcase::CACHE_KEY)
    @hit = fictions(:one)
    @outsider = fictions(:two)
    season = ShowcaseSeason.create!(name: 'Q1 2027', current: true)
    season.entries.create!(fiction: @hit, position: 1)
    @hit.banner.attach(showcase_banner_upload)
    @hit.lettering.attach(showcase_lettering_upload)
    @outsider.banner.attach(showcase_banner_upload)
    @outsider.lettering.attach(showcase_lettering_upload)
    @outsider.update!(short_description: 'Короткий опис твору поза сезоном вітрини.')
  end

  test 'index showcase shows only the ready season hit' do
    get fictions_path

    assert_select 'section[aria-label="Вітрина творів"] img[alt=?]', @hit.title
    assert_select 'section[aria-label="Вітрина творів"] img[alt=?]', @outsider.title, count: 0
    assert_select 'form[action=?]', next_fiction_showcase_fictions_path, count: 0
  end

  test 'index omits the showcase when no season hit has a kit' do
    @hit.lettering.purge
    Rails.cache.delete(Fictions::IndexShowcase::CACHE_KEY)

    get fictions_path

    assert_response :success
    assert_select 'section[aria-label="Вітрина творів"]', count: 0
    assert_select '.home-theme > div.py-6'
  end

  test 'index rotates when two season hits are ready' do
    season = ShowcaseSeason.current_season
    season.entries.create!(fiction: @outsider, position: 2)
    Rails.cache.delete(Fictions::IndexShowcase::CACHE_KEY)

    get fictions_path

    assert_select 'form[action=?][method=post]', next_fiction_showcase_fictions_path
    assert_select 'form[action=?][method=post]', prev_fiction_showcase_fictions_path
  end
end
