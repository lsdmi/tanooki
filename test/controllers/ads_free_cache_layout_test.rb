# frozen_string_literal: true

require 'test_helper'

class AdsFreeCacheLayoutTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  GUEST_CHAPTER_MAX_AGE = /\bmax-age=#{Chapters::GuestShowCaching::GUEST_HTTP_EXPIRY.to_i}\b/o
  GUEST_SHOW_MAX_AGE = /\bmax-age=#{Fictions::ShowCacheHelper::GUEST_HTTP_EXPIRY.to_i}\b/o

  setup do
    @reader = users(:user_two)
    @reader.update!(site_credits: 1, buymeacoffee_tier: nil, ads_free_until: 1.month.from_now)
    @chapter = chapters(:one)
    @fiction = @chapter.fiction
    Rails.cache.delete("fiction_#{@fiction.id}")
  end

  test 'guest chapter keeps ads and the same url drops them after a pass holder signs in' do
    with_production_adsense { get chapter_url(@chapter) }

    assert_select 'body[data-load-adsense="true"]'

    sign_in @reader
    with_production_adsense { get chapter_url(@chapter) }

    assert_select 'body[data-load-adsense="false"]'
  end

  test 'pass holder chapter fiction and catalog omit guest cache max-age' do
    sign_in @reader

    get chapter_url(@chapter)

    assert_no_match(GUEST_CHAPTER_MAX_AGE, response.headers['Cache-Control'].to_s)

    get fiction_url(@fiction)

    assert_no_match(GUEST_SHOW_MAX_AGE, response.headers['Cache-Control'].to_s)

    get fictions_path

    assert_no_match(GUEST_SHOW_MAX_AGE, response.headers['Cache-Control'].to_s)
  end

  test 'after purchase the catalog page hides adsense' do
    @reader.update!(ads_free_until: nil, site_credits: 1)
    sign_in @reader
    post ads_free_pass_url

    with_production_adsense { get fictions_path }

    assert_select 'body[data-load-adsense="false"]'
    assert_select '.reader-ad-slot', count: 0
  end

  test 'perk holder skips the adblock bait and keeps google scripts in production' do
    sign_in @reader

    with_production_adsense { get chapter_url(@chapter) }

    assert_select 'body[data-adblock-check="false"]'
    assert_select 'body[data-load-google-scripts="true"]'
    assert_no_match(/className = "adsbox"/, response.body)
  end

  test 'home announcement stays visible for a perk holder' do
    SiteAnnouncement.delete_all
    row = SiteAnnouncement.create!(
      slug: 'ads-free-home', title: 'Новина без реклами', cta_label: 'Далі',
      cta_path: '/fictions', starts_at: 1.hour.ago, ends_at: 1.week.from_now,
      priority: 1, audience: 'everyone'
    )
    sign_in @reader

    with_production_adsense do
      Search::TagCounts.stub(:call, {}) { get root_url }
    end

    assert_select "##{ActionView::RecordIdentifier.dom_id(row, :banner)}"
    assert_select 'body[data-load-adsense="false"]'
  end

  test 'perk holder still gets the cookie banner on studio' do
    sign_in @reader
    with_production_adsense { get studio_section_path(section: 'shop') }

    assert_select '#cookie-consent-banner'
    assert_select 'body[data-load-google-scripts="true"]'
    assert_select 'body[data-load-adsense="false"]'
  end

  test 'privacy and login still render the cookie banner' do
    get privacy_path

    assert_select '#cookie-consent-banner'

    get new_user_session_path

    assert_select '#cookie-consent-banner'
  end

  private

  def with_production_adsense(&)
    Rails.stub(:env, ActiveSupport::StringInquirer.new('production'), &)
  end
end
