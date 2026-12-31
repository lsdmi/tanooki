# frozen_string_literal: true

require 'test_helper'

# A form inside a turbo frame follows redirects as frame requests. The frame
# layout has no flash toasts, so a leftover notice must reload the full page.
class TurboFrameFlashReloadTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @reader = users(:user_two)
    @reader.update!(site_credits: 1, buymeacoffee_tier: nil, ads_free_until: nil)
    sign_in @reader
  end

  test 'a frame request without flash keeps the minimal frame layout' do
    get studio_section_path(section: 'shop'), headers: { 'Turbo-Frame' => 'tab-content' }

    assert_select 'turbo-frame#tab-content'
    assert_select 'meta[name="turbo-visit-control"]', count: 0
    assert_select '#site-navbar', count: 0
  end

  test 'a framed purchase redirect asks Turbo to reload the full page' do
    follow_framed_ads_free_purchase

    assert_select 'meta[name="turbo-visit-control"][content="reload"]'
    assert_select '#site-navbar'
  end

  test 'a framed purchase redirect renders the shop flash toast' do
    follow_framed_ads_free_purchase

    assert_select '[data-controller="flash-toast"][data-flash-toast-message-value=?]',
                  I18n.t('studio.shop.items.ads_free.purchased')
  end

  test 'listing nudge forms on the chapters list break out of the frame' do
    fiction = prepare_listing_nudge_fiction

    get reading_url(fiction)

    complete = complete_fiction_listing_nudge_path(fiction)
    dismiss = dismiss_fiction_listing_nudge_path(fiction)

    assert_select "turbo-frame#chapters-list form[action='#{complete}'][data-turbo-frame='_top']"
    assert_select "turbo-frame#chapters-list form[action='#{dismiss}'][data-turbo-frame='_top']"
  end

  test 'a framed listing nudge redirect asks Turbo to reload the full page' do
    follow_framed_listing_nudge_complete

    assert_select 'meta[name="turbo-visit-control"][content="reload"]'
  end

  test 'a framed listing nudge redirect renders the flash toast' do
    follow_framed_listing_nudge_complete

    assert_select '[data-controller="flash-toast"][data-flash-toast-message-value=?]',
                  I18n.t('fictions.listing_nudges.notices.completed')
  end

  private

  def follow_framed_ads_free_purchase
    post ads_free_pass_url, headers: { 'Turbo-Frame' => 'tab-content' }
    follow_redirect!(headers: { 'Turbo-Frame' => 'tab-content' })
  end

  def prepare_listing_nudge_fiction
    fiction = fictions(:one)
    fiction.scanlator_ids = fiction.scanlators.ids
    fiction.update!(chapter_count: 5, expected_chapters: 5, completed_at: nil, listing_nudge_dismissals: {})
    sign_in users(:user_one)
    fiction
  end

  def follow_framed_listing_nudge_complete
    fiction = prepare_listing_nudge_fiction
    post complete_fiction_listing_nudge_url(fiction), headers: { 'Turbo-Frame' => 'chapters-list' }
    follow_redirect!(headers: { 'Turbo-Frame' => 'chapters-list' })
  end
end
