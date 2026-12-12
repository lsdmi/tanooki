# frozen_string_literal: true

require 'test_helper'

class StudioAccessTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test 'access page renders the API section' do
    sign_in users(:user_one)

    get studio_section_path(section: 'access')

    assert_response :success
    assert_select '#api-access'
  end

  test 'the teams tab no longer renders API tokens' do
    sign_in users(:user_one)

    get studio_section_path(section: 'teams')

    assert_response :success
    assert_select '#api-access', count: 0
  end

  test 'access is in the Особисте group of the rail' do
    sign_in users(:user_one)

    get studio_index_path

    assert_select '#default-tab p', text: 'Особисте'
    assert_select '#access-tab[data-slug=access]'
    assert_select '#settings-tab[data-slug=settings]'
  end
end
