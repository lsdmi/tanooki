# frozen_string_literal: true

require 'test_helper'

class FictionsIndexLcpTest < ActionDispatch::IntegrationTest
  setup do
    @fiction = fictions(:one)
    @fiction.cover.attach(valid_cover_upload) unless @fiction.cover.attached?
    @fiction.banner.attach(showcase_banner_upload)
    @fiction.lettering.attach(showcase_lettering_upload)
  end

  test 'index showcase is a banner strip without the old panel chrome' do
    visit_fictions_index_with_showcase

    stage = 'section.fictions-showcase-stage.w-full.outline-none[aria-label="Вітрина творів"]'

    assert_select "#{stage} .fictions-showcase-strip"
    assert_select 'div.max-w-screen-xl section.fictions-showcase-stage', count: 0
    assert_select '.fictions-showcase-banner'
  end

  test 'index showcase drops the old panel veil' do
    visit_fictions_index_with_showcase

    assert_select '.fictions-showcase-panel, .fictions-showcase-banner-veil', count: 0
  end

  test 'index showcase drops the book, kicker, and genres' do
    visit_fictions_index_with_showcase

    assert_select 'section[aria-label="Вітрина творів"] .book-object', count: 0
    assert_select 'section.fictions-showcase-stage p', text: 'Вітрина', count: 0
    assert_select 'section[aria-label="Вітрина творів"] a', text: @fiction.genres.first.name, count: 0
  end

  test 'index showcase invites artists through a styled Telegram hint' do
    visit_fictions_index_with_showcase

    assert_select 'section[aria-label="Вітрина творів"] a[href=?][target=_blank]',
                  'https://telegram.me/bakaInUa',
                  text: /Художникам|Шукаємо художників/
    assert_select 'section[aria-label="Вітрина творів"] a[title]', count: 0
    assert_select '#fictions-showcase-artists-hint[role=tooltip]', text: /ШІ-заглушки/
  end

  test 'index showcase keeps the artists invite on the banner' do
    visit_fictions_index_with_showcase

    assert_select '.fictions-showcase-frame > div.absolute.top-2 .justify-start'
  end

  test 'index showcase eager-loads the banner and lettering' do
    visit_fictions_index_with_showcase

    assert_select 'section[aria-label="Вітрина творів"] img[fetchpriority="high"][loading="eager"]', count: 1
    assert_select 'section[aria-label="Вітрина творів"] img[loading="eager"]', count: 2
    banner = 'section[aria-label="Вітрина творів"] .fictions-showcase-banner img'

    assert_select %(#{banner}[src*="/rails/active_storage/blobs"])
  end

  test 'index showcase keeps a single work without carousel chrome' do
    visit_fictions_index_with_showcase

    assert_select 'button[aria-label=?]', I18n.t('fictions.showcase.prev'), count: 0
    assert_select 'button[aria-label=?]', I18n.t('fictions.showcase.next'), count: 0
    assert_select 'a', text: 'Про твір', count: 0
  end

  test 'index omits sweetalert CSS until studio needs it' do
    visit_fictions_index_with_showcase

    assert_select 'link[href*="sweetal2"]', count: 0
  end

  test 'index does not eager-load hidden search modal posters' do
    visit_fictions_index_with_showcase

    assert_select '#ecommerce-search-modal img[loading="eager"]', count: 0
  end

  test 'index showcase offers arrows when the pool has more than one title' do
    stub_showcase_pool
    visit_stubbed_showcase

    arrow = '.fictions-showcase-frame .lg\\:px-8 button.fictions-showcase-arrow'

    assert_select "#{arrow}[aria-label=?]", I18n.t('fictions.showcase.prev')
    assert_select "#{arrow}[aria-label=?]", I18n.t('fictions.showcase.next')
    assert_select '.fictions-showcase-frame .hidden.sm\\:block button[aria-label=?]', I18n.t('fictions.showcase.next')
  end

  test 'showcase arrows stay inside the page column and post the next slide' do
    stub_showcase_pool
    visit_stubbed_showcase

    assert_select 'div.max-w-screen-xl section.fictions-showcase-stage', count: 0
    assert_select 'form[action=?][method=post]', next_fiction_showcase_fictions_path
  end

  test 'showcase rotation stays off the query string' do
    stub_showcase_pool
    visit_stubbed_showcase

    assert_select 'a[href*=?]', 'showcase=', count: 0
    assert_select '[data-controller="showcase-rotate"][data-action*="swipeEnd"]'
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
    other.banner.attach(showcase_banner_upload)
    other.lettering.attach(showcase_lettering_upload)
    @showcase_records = showcase_records([@fiction.id, other.id])
  end

  def visit_stubbed_showcase
    Fictions::IndexVariablesManager.stub(:showcase, @showcase_records) do
      get fictions_path
    end
  end

  def showcase_records(ids)
    Fiction.where(id: ids)
           .includes(:banner_attachment, :lettering_attachment)
           .to_a
  end
end
