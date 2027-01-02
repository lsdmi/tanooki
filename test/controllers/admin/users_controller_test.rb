# frozen_string_literal: true

require 'test_helper'

module Admin
  class UsersControllerTest < ActionDispatch::IntegrationTest
    include Devise::Test::IntegrationHelpers

    setup do
      @admin = users(:user_one)
      @member = users(:user_two)
      @member.update!(site_credits: 3)
      sign_in @admin
    end

    test 'shows balance and ledger for a user' do
      SiteCredits::Apply.call(user: @member, delta: -1, reason: 'spend_feature_request')
      get admin_user_path(@member)

      assert_response :success
      assert_select 'h1', text: @member.name
      assert_match I18n.t('site_credits.reasons.spend_feature_request'), response.body
    end

    test 'shows none when membership tier is blank' do
      get admin_user_path(@member)

      assert_response :success
      assert_match I18n.t('admin.users.tiers.none'), response.body
    end

    test 'shows membership tier when set' do
      @member.update!(buymeacoffee_tier: 'patron')
      get admin_user_path(@member)

      assert_response :success
      assert_match I18n.t('admin.users.tiers.patron'), response.body
    end

    test 'shows a live ads-free pass and perk state' do
      @member.update!(buymeacoffee_tier: nil, ads_free_until: 2.months.from_now)
      get admin_user_path(@member)

      assert_response :success
      assert_match I18n.l(@member.ads_free_until, format: :short), response.body
      assert_match I18n.t('admin.users.ads_free_perk_on'), response.body
    end

    test 'shows the reader AI-translation flag as off by default' do
      get admin_user_path(@member)

      assert_response :success
      assert_match I18n.t('admin.users.hide_ai_translations'), response.body
      assert_match I18n.t('admin.users.hide_ai_off'), response.body
    end

    test 'shows the reader AI-translation flag when the account hides them' do
      @member.update!(hide_ai_translations: true)
      get admin_user_path(@member)

      assert_response :success
      assert_match I18n.t('admin.users.hide_ai_on'), response.body
    end

    test 'non-admin is redirected' do
      sign_in @member
      get admin_user_path(@member)

      assert_redirected_to root_path
    end
  end
end
