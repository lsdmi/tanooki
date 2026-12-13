# frozen_string_literal: true

require 'test_helper'

class TurboBatch1BrowseTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test 'library index browse links do not disable Turbo Drive' do
    sign_in users(:user_two)

    get library_url

    assert_response :success
    assert_no_match(/turbo:\s*false|data-turbo="false"/, response.body)
  end
end
