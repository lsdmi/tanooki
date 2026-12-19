# frozen_string_literal: true

require 'test_helper'

class FictionsShowcaseRotationTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    sign_in users(:user_one)
  end

  test 'another showcase work redirects without a query param' do
    post next_fiction_showcase_fictions_path

    assert_redirected_to fictions_path
    follow_redirect!

    assert_response :success
    assert_equal '/fictions', path
  end

  test 'previous showcase work redirects without a query param' do
    post prev_fiction_showcase_fictions_path

    assert_redirected_to fictions_path
    follow_redirect!

    assert_response :success
    assert_equal '/fictions', path
  end
end
