# frozen_string_literal: true

require 'test_helper'

# The Studio «Профіль» tab: account, content filter and notification settings as sections of one screen.
class StudioProfileTabTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    sign_in users(:user_two)
    get studio_index_path(tab: 'profile')
  end

  test 'sections are tabs' do
    assert_select '[role=tablist] a[role=tab][data-tabs-target=tab]', count: 3
  end

  test 'the account tab is selected first' do
    assert_select 'a#profile-tab-account[aria-selected=true]', text: 'Акаунт'
    assert_select 'a#profile-tab-content[aria-selected=false]', text: 'Контент'
  end

  test 'the notifications tab follows the content one' do
    assert_select 'a#profile-tab-notifications[aria-selected=false]', text: 'Сповіщення'
  end

  test 'only the account panel is open' do
    assert_select 'section#profile-panel-account:not([hidden]) #user_avatar_id'
    assert_select 'section#profile-panel-content[hidden] #content-filter-card'
    assert_select 'section#profile-panel-notifications[hidden] #notification-settings-card'
  end
end
