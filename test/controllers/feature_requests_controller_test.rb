# frozen_string_literal: true

require 'test_helper'

class FeatureRequestsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:user_two)
    @user.update!(feature_request_credits: 1)
    sign_in @user
  end

  test 'index requires sign in' do
    sign_out @user

    get feature_requests_path

    assert_redirected_to new_user_session_path
  end

  test 'index shows the form when credits remain' do
    get feature_requests_path

    assert_response :success
    assert_select 'form[action=?]', feature_requests_path
    assert_select 'a[href=?]', 'https://www.buymeacoffee.com/bakaInUa'
  end

  test 'index hides the form when there are no credits' do
    @user.update!(feature_request_credits: 0)

    get feature_requests_path

    assert_response :success
    assert_select 'form[action=?]', feature_requests_path, count: 0
  end

  test 'create spends one credit and redirects' do
    assert_difference -> { @user.feature_requests.count }, 1 do
      post feature_requests_path, params: { feature_request: { title: 'Нова ідея', description: 'Деталі ідеї' } }
    end

    assert_redirected_to feature_requests_path
    assert_equal 0, @user.reload.feature_request_credits
  end

  test 'create without credits does not create a row' do
    @user.update!(feature_request_credits: 0)

    assert_no_difference -> { FeatureRequest.count } do
      post feature_requests_path, params: { feature_request: { title: 'Ідея', description: 'Опис' } }
    end

    assert_response :unprocessable_content
  end
end
