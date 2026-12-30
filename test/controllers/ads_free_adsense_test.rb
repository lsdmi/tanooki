# frozen_string_literal: true

require 'test_helper'

class AdsFreeAdsenseTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @reader = users(:user_two)
    @reader.update!(buymeacoffee_tier: nil, ads_free_until: nil)
    @fiction = fictions(:one)
    @chapter = chapters(:one)
    Rails.cache.delete("fiction_#{@fiction.id}")
  end

  test 'production keeps ads for a guest' do
    with_production_adsense { get chapter_url(@chapter) }

    assert_adsense_on
  end

  test 'production keeps ads for an ordinary reader' do
    sign_in @reader
    with_production_adsense { get chapter_url(@chapter) }

    assert_adsense_on
  end

  test 'production keeps ads for an admin without membership or pass' do
    admin = users(:user_one)
    admin.update!(buymeacoffee_tier: nil, ads_free_until: nil)
    sign_in admin
    with_production_adsense { get chapter_url(@chapter) }

    assert_adsense_on
  end

  test 'production hides ads for a supporter on browse and reader pages' do
    assert_tier_hides_ads('supporter')
  end

  test 'production hides ads for a patron on browse and reader pages' do
    assert_tier_hides_ads('patron')
  end

  test 'production hides ads while a prepaid pass is live' do
    @reader.update!(ads_free_until: 1.month.from_now)
    sign_in @reader

    assert_perk_hides_ads_on_core_pages
  end

  private

  def with_production_adsense(&)
    Rails.stub(:env, ActiveSupport::StringInquirer.new('production'), &)
  end

  def assert_tier_hides_ads(tier)
    @reader.update!(buymeacoffee_tier: tier)
    sign_in @reader

    assert_perk_hides_ads_on_core_pages
  end

  def assert_perk_hides_ads_on_core_pages
    with_production_adsense do
      Search::TagCounts.stub(:call, {}) { get root_url }

      assert_core_page_without_ads

      get fictions_path

      assert_core_page_without_ads

      get fiction_url(@fiction)

      assert_core_page_without_ads

      get chapter_url(@chapter)

      assert_core_page_without_ads
    end
  end

  def assert_core_page_without_ads
    assert_response :success
    assert_adsense_off
  end

  def assert_adsense_on
    assert_select 'body[data-load-adsense="true"]'
    assert_select 'body[data-adblock-check="true"]'
  end

  def assert_adsense_off
    assert_select 'body[data-load-adsense="false"]'
    assert_select 'body[data-adblock-check="false"]'
  end
end
