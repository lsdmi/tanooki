# frozen_string_literal: true

require 'test_helper'

# The account-wide switch and the muted list on the Studio profile tab.
class NotificationSettingsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @reader = users(:user_two)
    sign_in @reader
  end

  test 'guests are sent to sign in' do
    sign_out @reader

    patch notification_settings_path, params: { notifications_enabled: 'false' }

    assert_redirected_to new_user_session_path
  end

  test 'turning notifications off saves the switch' do
    patch notification_settings_path, params: { notifications_enabled: 'false' }, as: :turbo_stream

    assert_response :success
    assert_not @reader.reload.notifications_enabled
  end

  test 'turning notifications back on saves the switch' do
    @reader.update_column(:notifications_enabled, false)

    patch notification_settings_path, params: { notifications_enabled: 'true' }, as: :turbo_stream

    assert @reader.reload.notifications_enabled
  end

  test 'the card is replaced with the new state and a notice' do
    patch notification_settings_path, params: { notifications_enabled: 'false' }, as: :turbo_stream

    assert_select "turbo-stream[action=replace][target='notification-settings-card']"
    assert_includes response.body, 'Сповіщення вимкнено'
    assert_includes response.body, 'Сповіщення про нові розділи вимкнено'
  end

  test 'a missing value is a bad request' do
    patch notification_settings_path, as: :turbo_stream

    assert_response :bad_request
  end

  test 'a reader who switched off is skipped by the next fan-out' do
    chapter = chapters(:one)
    ReadingProgress.create!(user: @reader, fiction: chapter.fiction, chapter:, status: :active)

    patch notification_settings_path, params: { notifications_enabled: 'false' }, as: :turbo_stream

    assert_not_includes Notifications::Subscribers.for(chapter).pluck(:user_id), @reader.id
  end
end
