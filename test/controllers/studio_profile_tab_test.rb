# frozen_string_literal: true

require 'test_helper'

# Studio «Профіль» holds the account form. The 18+ filter and notifications moved to «Налаштування».
class StudioProfileTabTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    sign_in users(:user_two)
  end

  test 'profile is the account form without section tabs' do
    get studio_index_path(tab: 'profile')

    assert_select '[role=tablist]', count: 0
    assert_select 'section#profile-account #user_avatar_id'
  end

  test 'profile no longer carries the content filter or notification cards' do
    get studio_index_path(tab: 'profile')

    assert_select '#content-filter-card', count: 0
    assert_select '#notification-settings-card', count: 0
  end

  test 'profile forwards legacy #content and #notifications links to settings' do
    get studio_index_path(tab: 'profile')

    assert_select '[data-controller~=studio-legacy-anchor][data-studio-legacy-anchor-settings-path-value=?]',
                  studio_section_path(section: 'settings')
  end

  test 'settings page holds the content filter and the notification sections' do
    get studio_section_path(section: 'settings')

    assert_response :success
    assert_select 'section#content #content-filter-card'
    assert_select 'section#notifications #notification-settings-card'
  end
end
