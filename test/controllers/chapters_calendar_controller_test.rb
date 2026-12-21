# frozen_string_literal: true

require 'test_helper'

class ChaptersCalendarControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test 'should get index' do
    get calendar_fictions_path

    assert_response :success
    assert_select '.home-theme'
    assert_select 'header h1', text: 'Календар оновлень'
  end

  test 'index renders a mobile day switcher above the works' do
    get calendar_fictions_path

    assert_select '[data-controller="calendar-days"] [role="tablist"]'
    assert_select '[role="tab"]', count: 3
  end

  test 'index omits the old page backdrop' do
    get calendar_fictions_path

    assert_select '.home-backdrop', count: 0
    assert_select '[data-controller="lazy-bg"][data-lazy-bg-url-value*="psyduck"]', count: 0
  end

  test 'subscriptions param without sign in shows all updates' do
    get calendar_fictions_path(subscriptions: true)

    assert_response :success
    assert_not assigns(:subscriptions_filter_active)
  end

  test 'subscriptions param with sign in filters calendar' do
    sign_in users(:user_one)
    get calendar_fictions_path(subscriptions: true)

    assert_response :success
    assert assigns(:subscriptions_filter_active)
  end

  test 'a signed-in reader gets a link to the library' do
    sign_in users(:user_one)
    get calendar_fictions_path

    assert_select "a[href='#{library_path}']", text: /Читальня/
  end

  test 'a guest gets no link to the library' do
    get calendar_fictions_path

    assert_select "a[href='#{library_path}']", text: /Читальня/, count: 0
  end

  test 'subscriptions=1 still activates filter when signed in' do
    sign_in users(:user_one)
    get calendar_fictions_path(subscriptions: 1)

    assert assigns(:subscriptions_filter_active)
  end

  test 'index as turbo_stream replaces calendar frame' do
    get calendar_fictions_path(format: :turbo_stream)

    assert_response :success
    assert_equal 'text/vnd.turbo-stream.html', response.media_type
    assert_calendar_turbo_stream_body
  end

  private

  def assert_calendar_turbo_stream_body
    assert_includes response.body, 'turbo-stream'
    assert_includes response.body, 'chapters_calendar_updates'
    assert_select 'turbo-stream[target="application-notice"]'
    assert_select 'turbo-stream[target="application-alert"]'
  end
end
