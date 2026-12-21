# frozen_string_literal: true

require 'test_helper'

class HomeAdsenseBannersTest < ActionDispatch::IntegrationTest
  test 'homepage renders dual adsense banner row in development preview' do
    Rails.stub(:env, ActiveSupport::StringInquirer.new('development')) do
      Search::TagCounts.stub(:call, {}) { get root_url }

      assert_response :success
      assert_select 'section.home-banners[aria-label="Реклама"]', count: 1
      assert_select '.home-banner-slot--preview', count: 2
    end
  end

  test 'homepage loads adsense slot stylesheet deferred in development preview' do
    Rails.stub(:env, ActiveSupport::StringInquirer.new('development')) do
      Search::TagCounts.stub(:call, {}) { get root_url }

      assert_select 'link[href*="adsense_slots"][data-turbo-track="dynamic"][media="print"][onload]'
    end
  end

  test 'homepage renders videos grid with two promo slots' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_response :success
    assert_select 'section.home-videos-ads', count: 1
    assert_select 'section.home-videos-ads .home-videos-ads__slot', count: 2
  end

  test 'homepage videos grid includes telegram and buymeacoffee promo banners' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select 'section.home-videos-ads a.community-banner[href*="telegram"], ' \
                  'section.home-videos-ads a.community-banner[href*="t.me"]',
                  minimum: 1
    assert_select 'section.home-videos-ads a.buymeacoffee-banner[href*="buymeacoffee.com"]',
                  count: 1
  end

  test 'homepage promo banners do not emit inline background images' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select 'section.home-videos-ads [style*="background-image"]', count: 0
  end

  test 'homepage promo links stay quiet catalog text' do
    Search::TagCounts.stub(:call, {}) { get root_url }

    assert_select 'section.home-videos-ads a.bg-fg', count: 0
    assert_select 'section.home-videos-ads a.text-fg-muted', count: 2
  end
end
