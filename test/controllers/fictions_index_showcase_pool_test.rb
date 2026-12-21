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

  test 'index shows pager pills when two season hits are ready' do
    ready_second_hit

    get fictions_path

    assert_select '.fictions-showcase-pager-hit', count: 2
    assert_select '.fictions-showcase-pager-hit.is-active', count: 1
    assert_select '[data-showcase-rotate-slides-value]'
  end

  test 'pager slides carry the local rotation payload' do
    ready_second_hit

    get fictions_path

    slides = JSON.parse(css_select('[data-showcase-rotate-slides-value]').first['data-showcase-rotate-slides-value'])

    assert_equal [@hit.title, @outsider.title], slides.pluck('title')
    assert_equal fiction_path(@hit), slides.first['href']
  end

  test 'goto opens the chosen season hit' do
    ready_second_hit

    post goto_fiction_showcase_fictions_path, params: { index: 1 }
    follow_redirect!

    assert_select 'section[aria-label="Вітрина творів"] img[alt=?]', @outsider.title
  end

  test 'index omits pager pills for a single ready hit' do
    get fictions_path

    assert_select '.fictions-showcase-pager-hit', count: 0
    assert_select 'form[action=?]', goto_fiction_showcase_fictions_path, count: 0
  end

  private

  def ready_second_hit
    ShowcaseSeason.current_season.entries.create!(fiction: @outsider, position: 2)
    Rails.cache.delete(Fictions::IndexShowcase::CACHE_KEY)
  end
end
