# frozen_string_literal: true

require 'test_helper'

class HomeCatalogChromeTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include ContinueReadingHelper

  test 'home omits the continue reading rail' do
    sign_in users(:user_one)
    seed_continue_readings(users(:user_one), Fictions::IndexContinueReading::MIN_COUNT)

    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select '#fictions-index-continue-reading', count: 0
  end

  test 'home omits genre chips' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select 'nav[aria-label="Жанри"]', count: 0
  end

  test 'popular ranobe sits below the hero with extra top space' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select 'section.pt-8.sm\\:pt-10.lg\\:pt-14 #home-popular-ranobe'
  end

  test 'home shell matches the catalog page field' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select '.home-theme.min-h-screen.bg-page'
  end

  test 'home hero omits the page-colored wash at the bottom' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select 'section .bg-gradient-to-t.from-page', count: 0
  end

  test 'home hero sits without a landing drop shadow' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select '.home-theme [class*="shadow-[0_24px_52px"]', count: 0
  end

  test 'home focus rings use the catalog brand color' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_no_match(/ring-violet/, response.body)
    assert_select 'a.focus-visible\\:ring-brand', minimum: 1
  end
end
