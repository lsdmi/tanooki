# frozen_string_literal: true

require 'test_helper'

class StudioShopTabTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:user_two)
    @user.update!(site_credits: 4)
    sign_in @user
  end

  test 'shop tab shows live ideas row with price in uah' do
    get studio_section_path(section: 'shop')

    assert_response :success
    assert_select '#studio-shop-balance'
    snippets = [
      '≈ 600 грн',
      '≈ 150 грн',
      I18n.t('studio.shop.coming_soon_footer'),
      feature_requests_path
    ]

    assert_equal(snippets, snippets.select { |text| response.body.include?(text) })
  end

  test 'shop tab shows empty state ledger and bmc ideas cta' do
    @user.update!(site_credits: 0)
    SiteCredits::Apply.call(user: @user, delta: 1, reason: 'bmc_grant')
    SiteCredits::Apply.call(user: @user, delta: -1, reason: 'spend_feature_request')
    @user.update!(site_credits: 0)

    get studio_section_path(section: 'shop')

    assert_response :success
    snippets = [
      I18n.t('studio.shop.empty_balance'),
      I18n.t('studio.shop.items.ideas.cta_need_credits'),
      I18n.t('site_credits.reasons.bmc_grant')
    ]

    assert_equal(snippets, snippets.select { |text| response.body.include?(text) })
  end
end
