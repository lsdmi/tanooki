# frozen_string_literal: true

require 'test_helper'

class StudioShopAdsFreeTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:user_two)
    @user.update!(site_credits: 2, buymeacoffee_tier: nil, ads_free_until: nil)
    sign_in @user
  end

  test 'shop tab offers a year without ads for one credit' do
    get studio_section_path(section: 'shop')

    snippets = [
      I18n.t('studio.shop.items.ads_free.title'),
      I18n.t('studio.shop.items.ads_free.price'),
      I18n.t('studio.shop.items.ads_free.cta'),
      I18n.t('studio.shop.can_spend_ads_free'),
      ads_free_pass_path
    ]

    assert_equal(snippets, snippets.select { |text| response.body.include?(text) })
    assert_select "form[action='#{ads_free_pass_path}'] button span.grid", count: 1
  end

  test 'shop tab shows the pass end date and extend action' do
    @user.update!(ads_free_until: 3.months.from_now)

    get studio_section_path(section: 'shop')

    snippets = [
      I18n.t('studio.shop.items.ads_free.active_until', date: I18n.l(@user.ads_free_until, format: :short)),
      I18n.t('studio.shop.items.ads_free.cta_extend'),
      ads_free_pass_path
    ]

    assert_equal(snippets, snippets.select { |text| response.body.include?(text) })
  end

  test 'shop tab shows ads-free as included for a subscriber' do
    @user.update!(buymeacoffee_tier: 'supporter')

    get studio_section_path(section: 'shop')

    snippets = [
      I18n.t('studio.shop.items.ads_free.included'),
      I18n.t('studio.shop.items.ads_free.title')
    ]

    assert_equal(snippets, snippets.select { |text| response.body.include?(text) })
    assert_not_includes response.body, ads_free_pass_path
  end

  test 'spend copy does not promise art or originals' do
    get studio_section_path(section: 'shop')

    spend_line = [
      I18n.t('studio.shop.can_spend_ideas'),
      I18n.t('studio.shop.can_spend_audio'),
      I18n.t('studio.shop.can_spend_ads_free')
    ].join

    assert_includes response.body, I18n.t('studio.shop.can_spend_ads_free')
    assert_no_match(/арти|ориджинал/i, spend_line)
  end
end
