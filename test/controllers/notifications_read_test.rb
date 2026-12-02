# frozen_string_literal: true

require 'test_helper'

# Reading rows: opening one (read) and «Позначити все прочитаним» (read_all).
class NotificationsReadTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include NotificationReadersHelper

  setup do
    @reader = users(:user_two)
    @first = create_notification(@reader, chapters(:one))
    @second = create_notification(@reader, chapters(:two))
    @elsewhere = create_notification(@reader, chapters(:three))
    @foreign = create_notification(users(:user_one), chapters(:one))
    sign_in @reader
  end

  test 'guests cannot read a row' do
    sign_out @reader

    patch read_notification_path(@first)

    assert_redirected_to new_user_session_path
  end

  test 'guests cannot read all' do
    sign_out @reader

    post read_all_notifications_path

    assert_redirected_to new_user_session_path
  end

  test 'opening a row reads the whole fiction' do
    patch read_notification_path(@first)

    assert_response :no_content
    assert_not_nil @first.reload.read_at
    assert_not_nil @second.reload.read_at
  end

  test 'opening a row leaves the other fictions and readers alone' do
    patch read_notification_path(@first)

    assert_nil @elsewhere.reload.read_at
    assert_nil @foreign.reload.read_at
  end

  test 'another reader notification cannot be read' do
    patch read_notification_path(@foreign)

    assert_response :not_found
    assert_nil @foreign.reload.read_at
  end

  test 'read all goes back to the library and says so' do
    post read_all_notifications_path

    assert_redirected_to library_path
    assert_equal 'Усе позначено прочитаним', flash[:notice]
  end

  test 'read all reads every row of the reader' do
    post read_all_notifications_path

    assert_not_nil @first.reload.read_at
    assert_not_nil @second.reload.read_at
    assert_not_nil @elsewhere.reload.read_at
  end

  test 'read all leaves other readers alone' do
    post read_all_notifications_path

    assert_nil @foreign.reload.read_at
  end
end
