# frozen_string_literal: true

require 'test_helper'

class FictionsIndexLcpTest < ActionDispatch::IntegrationTest
  setup do
    @fiction = fictions(:one)
    @fiction.update!(short_description: 'A' * 100)
    @fiction.cover.attach(valid_cover_upload) unless @fiction.cover.attached?
  end

  test 'index showcase uses the page stage without banner scrims' do
    visit_fictions_index_with_showcase

    assert_select 'section.fictions-showcase-stage[aria-label="Вітрина творів"]'
    assert_select '.fictions-showcase-panel'
    assert_select '.fictions-showcase-banner-veil'
  end

  test 'index showcase stage stays free of page fill and inline style' do
    visit_fictions_index_with_showcase

    assert_select 'section.fictions-showcase-stage.bg-page', count: 0
    assert_select 'section.fictions-showcase-stage[style]', count: 0
    assert_select 'section.fictions-showcase-stage p', text: I18n.t('fictions.showcase.kicker')
  end

  test 'index showcase drops the old plate and loud kicker' do
    visit_fictions_index_with_showcase

    assert_select 'section.fictions-showcase-stage [aria-hidden="true"]', text: 'ВІТРИНА', count: 0
    assert_select '.fictions-showcase-plate', count: 0
    assert_select 'section[aria-label="Вітрина творів"] img', minimum: 1
  end

  test 'index showcase eager-loads only the cover and lazy-loads the banner art' do
    visit_fictions_index_with_showcase
    panel_image = '.fictions-showcase-panel img'

    assert_select 'section[aria-label="Вітрина творів"] img[fetchpriority="high"]', count: 1
    assert_select "#{panel_image}[loading=\"lazy\"]"
    assert_select "#{panel_image}[src*=\"representations\"], #{panel_image}[src*=\"active_storage\"]"
  end

  test 'index showcase keeps a single work without carousel chrome' do
    visit_fictions_index_with_showcase

    assert_select 'button[aria-label=?]', I18n.t('fictions.showcase.prev'), count: 0
    assert_select 'a', text: I18n.t('fictions.showcase.about')
    assert_select 'button', text: I18n.t('fictions.showcase.another'), count: 0
  end

  test 'index showcase does not lazy-load a background plate' do
    visit_fictions_index_with_showcase

    assert_select '[data-controller="lazy-bg"]', count: 0
  end

  test 'index omits sweetalert CSS until studio needs it' do
    visit_fictions_index_with_showcase

    assert_select 'link[href*="sweetal2"]', count: 0
  end

  test 'index showcase prefetches only the visible hero chapter CTA' do
    visit_fictions_index_with_showcase

    assert_select 'a[data-turbo-preload="true"][href*="/chapters/"]', count: 1
  end

  test 'index does not eager-load hidden search modal posters' do
    visit_fictions_index_with_showcase

    assert_select '#ecommerce-search-modal img[loading="eager"]', count: 0
  end

  test 'index showcase offers another work when the pool has more than one title' do
    stub_showcase_pool
    visit_stubbed_showcase

    assert_select 'section[aria-label="Вітрина творів"] .book-object', count: 1
    assert_select 'form[action=?][method=post]', next_fiction_showcase_fictions_path
    assert_select 'form[action=?][method=post]', prev_fiction_showcase_fictions_path
  end

  test 'another showcase work stays a text action without a query param' do
    stub_showcase_pool
    visit_stubbed_showcase

    assert_select 'button', text: I18n.t('fictions.showcase.another')
    assert_select 'a', text: I18n.t('fictions.showcase.about')
    assert_select 'a[href*=?]', 'showcase=', count: 0
  end

  test 'showcase rotation listens for arrow keys' do
    stub_showcase_pool
    visit_stubbed_showcase

    assert_select 'button[aria-label=?]', I18n.t('fictions.showcase.prev'), count: 0
    assert_select '[data-controller="showcase-rotate"]'
  end

  private

  def visit_fictions_index_with_showcase
    records = showcase_records(@fiction.id)

    Fictions::IndexVariablesManager.stub(:showcase, records) do
      get fictions_path
    end
  end

  def stub_showcase_pool
    other = fictions(:two)
    other.update!(short_description: 'B' * 80)
    other.cover.attach(valid_cover_upload) unless other.cover.attached?
    @showcase_records = showcase_records([@fiction.id, other.id])
  end

  def visit_stubbed_showcase
    Fictions::IndexVariablesManager.stub(:showcase, @showcase_records) do
      get fictions_path
    end
  end

  def showcase_records(ids)
    Fiction.where(id: ids)
           .includes(:fiction_ratings, :cover_attachment, :banner_attachment, :genres)
           .to_a
  end
end
