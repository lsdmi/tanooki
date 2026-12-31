# frozen_string_literal: true

require 'test_helper'

# Studio tab content sits in turbo-frame#tab-content. Forms that redirect with a
# flash must target _top, otherwise the toast only appears after a full reload.
class StudioFrameFlashTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @reader = users(:user_two)
    @reader.update!(site_credits: 1, buymeacoffee_tier: nil, ads_free_until: nil)
    sign_in @reader
  end

  test 'ads-free purchase form breaks out of the studio tab frame' do
    get studio_section_path(section: 'shop')

    assert_select "form[action='#{ads_free_pass_path}'][data-turbo-frame='_top']"
  end

  test 'purchase redirect on a full page shows the shop flash toast' do
    post ads_free_pass_url
    follow_redirect!

    assert_select '[data-controller="flash-toast"][data-flash-toast-message-value=?]',
                  I18n.t('studio.shop.items.ads_free.purchased')
  end
end
