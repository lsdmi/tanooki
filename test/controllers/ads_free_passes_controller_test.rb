# frozen_string_literal: true

require 'test_helper'

module AdsFree
  class PassesControllerTest < ActionDispatch::IntegrationTest
    include Devise::Test::IntegrationHelpers

    setup do
      @reader = users(:user_two)
      @reader.update!(site_credits: 1, buymeacoffee_tier: nil, ads_free_until: nil)
    end

    test 'guest is sent to sign in' do
      post ads_free_pass_url

      assert_redirected_to new_user_session_path
    end

    test 'purchase redirects to the shop and hides ads on the next page' do
      sign_in @reader

      post ads_free_pass_url

      assert_redirected_to studio_section_path(section: 'shop')
      assert_equal I18n.t('studio.shop.items.ads_free.purchased'), flash[:notice]
      assert_equal 0, @reader.reload.site_credits
    end

    test 'the next reader page hides ads after a purchase' do
      sign_in @reader
      post ads_free_pass_url

      Rails.stub(:env, ActiveSupport::StringInquirer.new('production')) do
        get chapter_url(chapters(:one))
      end

      assert_select 'body[data-load-adsense="false"]'
    end

    test 'purchase without a credit returns to the shop with an alert' do
      @reader.update!(site_credits: 0)
      sign_in @reader

      post ads_free_pass_url

      assert_redirected_to studio_section_path(section: 'shop')
      assert_equal AdsFree::Purchase::NO_CREDIT, flash[:alert]
    end
  end
end
