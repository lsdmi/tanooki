# frozen_string_literal: true

require 'test_helper'

class UsersControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @avatar_id = 1
    @user = users(:user_one)
  end

  test "should update user's avatar" do
    sign_in @user

    put user_path(@user), params: { user: { avatar_id: @avatar_id, name: 'John Doe' } }

    @user.reload

    assert_equal @avatar_id, @user.avatar_id

    assert_response :success
    assert_equal 'text/vnd.turbo-stream.html', response.media_type
  end
end
