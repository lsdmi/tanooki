# frozen_string_literal: true

require 'test_helper'

class NotificationMutesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include NotificationReadersHelper

  setup do
    @reader = users(:user_two)
    @fiction = fictions(:one)
    @target = "turbo-stream[action=replace][target='library-follow-#{@fiction.id}']"
    sign_in @reader
  end

  test 'guests are sent to sign in' do
    sign_out @reader

    post notification_mutes_path, params: { fiction_id: @fiction.id }

    assert_redirected_to new_user_session_path
  end

  test 'muting a fiction stores the mute' do
    assert_difference -> { @reader.notification_mutes.count }, 1 do
      mute
    end

    assert_equal @fiction.id, @reader.notification_mutes.sole.fiction_id
  end

  test 'muting swaps the bell for «Слідкувати знову» that unmutes' do
    mute

    assert_equal Mime[:turbo_stream], response.media_type
    assert_select "#{@target} form[action='#{notification_mute_path(@reader.notification_mutes.sole)}']"
    assert_select "#{@target} button", text: 'Слідкувати знову'
  end

  test 'muting confirms it with a notice' do
    mute

    assert_includes response.body, "Не сповіщатимемо про нові розділи «#{@fiction.title}»"
  end

  test 'muting twice keeps one mute' do
    2.times { mute }

    assert_response :success
    assert_equal 1, @reader.notification_mutes.count
  end

  test 'a mute does not delete the notifications already in the inbox' do
    notification = create_notification(@reader, chapters(:one))

    mute

    assert Notification.exists?(notification.id)
  end

  test 'muting without turbo goes back to the library' do
    post notification_mutes_path, params: { fiction_id: @fiction.id }

    assert_redirected_to library_path
    assert_equal 1, @reader.notification_mutes.count
  end

  test 'an unknown fiction is not found' do
    post notification_mutes_path, params: { fiction_id: 0 }, as: :turbo_stream

    assert_response :not_found
  end

  test 'unmuting removes the mute' do
    existing = NotificationMute.create!(user: @reader, fiction: @fiction)

    delete notification_mute_path(existing), as: :turbo_stream

    assert_response :success
    assert_not NotificationMute.exists?(existing.id)
  end

  test 'unmuting offers «Не слідкувати» again' do
    delete notification_mute_path(NotificationMute.create!(user: @reader, fiction: @fiction)), as: :turbo_stream

    assert_select "#{@target} form[action='#{notification_mutes_path}'] input[name=fiction_id][value='#{@fiction.id}']"
    assert_select "#{@target} button", text: 'Не слідкувати за цим твором'
  end

  test 'muting marks the row and unmuting clears the mark' do
    mute
    mark = "turbo-stream[action=replace][target='library-muted-#{@fiction.id}']"

    assert_select "#{mark} [data-muted-mark]", text: 'Без сповіщень'

    delete notification_mute_path(@reader.notification_mutes.sole), as: :turbo_stream

    assert_select mark
    assert_select "#{mark} [data-muted-mark]", count: 0
  end

  test 'unmuting also drops the row from the Studio muted list' do
    delete notification_mute_path(NotificationMute.create!(user: @reader, fiction: @fiction)), as: :turbo_stream

    assert_select "turbo-stream[action=remove][target='notification-muted-#{@fiction.id}']"
  end

  test 'another reader mute cannot be removed' do
    foreign = NotificationMute.create!(user: users(:user_one), fiction: @fiction)

    delete notification_mute_path(foreign), as: :turbo_stream

    assert_response :not_found
    assert NotificationMute.exists?(foreign.id)
  end

  test 'a muted reader is skipped by the next fan-out' do
    mute
    ReadingProgress.create!(user: @reader, fiction: @fiction, chapter: chapters(:one), status: :active)

    assert_not_includes Notifications::Subscribers.for(chapters(:two)).pluck(:user_id), @reader.id
  end

  private

  def mute
    post notification_mutes_path, params: { fiction_id: @fiction.id }, as: :turbo_stream
  end
end
