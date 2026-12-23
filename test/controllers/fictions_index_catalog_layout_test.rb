# frozen_string_literal: true

require 'test_helper'

class FictionsIndexCatalogLayoutTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include ContinueReadingHelper

  test 'guest catalog omits the continue reading rail' do
    get fictions_path

    assert_response :success
    assert_select '#fictions-index-continue-reading', count: 0
  end

  test 'signed in catalog hides continue reading below eight works' do
    sign_in users(:user_one)

    get fictions_path

    assert_select '#fictions-index-continue-reading', count: 0
  end

  test 'signed in catalog shows continue reading under the hero' do
    sign_in users(:user_one)
    seed_continue_readings(users(:user_one), Fictions::IndexContinueReading::MIN_COUNT)

    get fictions_path

    assert_select '#fictions-index-continue-reading', text: /Продовжити читати/
    assert_select '[aria-label="Продовжити читати"] a[href*="/chapters/"]', minimum: 1
  end

  test 'continue reading points at the library and names the stopped chapter' do
    sign_in users(:user_one)
    seed_continue_readings(users(:user_one), Fictions::IndexContinueReading::MIN_COUNT)

    get fictions_path

    assert_select '[aria-labelledby="fictions-index-continue-reading"] a[href=?]', library_path
    assert_select '[aria-label="Продовжити читати"]', text: /Розд\. 1/
  end

  test 'ads sit after the first catalog rails' do
    sign_in users(:user_one)

    Rails.stub(:env, ActiveSupport::StringInquirer.new('development')) do
      get fictions_path
    end

    assert_operator response.body.index('index-banners'), :>, response.body.index('fictions-index-hot-novelty')
  end

  test 'genre chips start at the left edge as a catalog break' do
    get fictions_path

    assert_select 'nav[aria-label="Жанри"] ul.justify-start', minimum: 1
    assert_select 'nav[aria-label="Жанри"] span.bg-line-strong\\/70', count: 2
    assert_select 'nav[aria-label="Жанри"] a[href=?]', alphabetical_fictions_path, text: 'Усі жанри'
  end

  test 'genre chips keep tighter spacing on small screens' do
    get fictions_path

    assert_select 'nav[aria-label="Жанри"].mb-4.sm\\:mb-8'
    assert_select 'nav[aria-label="Жанри"] ul.sm\\:justify-center', count: 0
  end

  test 'later catalog breaks are not chip rows' do
    get fictions_path

    assert_select 'nav[aria-label="Оригінали і фанфіки"]', count: 0
    assert_select 'nav[aria-label="Писальня, сховище і календар"]', count: 0
  end

  test 'header search stays a compact icon button' do
    get fictions_path

    assert_select '#eCommerceSearchModalButton.size-9'
    assert_select '#eCommerceSearchModalButton', text: /Пошук творів/, count: 0
  end
end
