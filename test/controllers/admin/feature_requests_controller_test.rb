# frozen_string_literal: true

require 'test_helper'

module Admin
  class FeatureRequestsControllerTest < ActionDispatch::IntegrationTest
    include Devise::Test::IntegrationHelpers

    setup do
      @admin = users(:user_one)
      @member = users(:user_two)
      @member.update!(feature_request_credits: 0)
      @idea = FeatureRequest.create!(
        user: @member, title: 'Темна тема', description: 'Для нічного читання'
      )
    end

    test 'an admin sees submitted ideas' do
      sign_in @admin

      get admin_feature_requests_url

      assert_response :success
      assert_select 'h2', text: 'Темна тема'
    end

    test 'a member cannot open the admin list' do
      sign_in @member

      get admin_feature_requests_url

      assert_redirected_to root_path
    end

    test 'an admin can accept an idea' do
      sign_in @admin

      patch admin_feature_request_url(@idea), params: { feature_request: { status: 'accepted' } }

      assert_redirected_to admin_feature_requests_path
      assert_predicate @idea.reload, :accepted?
      assert_equal 0, @member.reload.feature_request_credits
    end

    test 'decline without a reason fails and keeps the credit' do
      sign_in @admin

      patch admin_feature_request_url(@idea),
            params: { feature_request: { status: 'declined', admin_note: '' } }

      assert_redirected_to admin_feature_requests_path
      assert_predicate @idea.reload, :submitted?
      assert_equal 0, @member.reload.feature_request_credits
    end

    test 'decline with a reason refunds one credit' do
      sign_in @admin

      patch admin_feature_request_url(@idea),
            params: { feature_request: { status: 'declined', admin_note: 'Поза скоупом' } }

      assert_redirected_to admin_feature_requests_path
      assert_predicate @idea.reload, :declined?
      assert_equal 1, @member.reload.feature_request_credits
    end
  end
end
