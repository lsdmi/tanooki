# frozen_string_literal: true

require 'test_helper'

# Connect and disconnect from the notification settings card.
class TelegramLinksControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include TelegramBotHelper

  setup do
    configure_bot
    @reader = users(:user_two)
    sign_in @reader
  end

  teardown { unconfigure_bot }

  test 'guests are sent to sign in' do
    sign_out @reader

    post telegram_link_path, as: :turbo_stream

    assert_redirected_to new_user_session_path
  end

  test 'an unconfigured bot offers nothing' do
    unconfigure_bot

    post telegram_link_path, as: :turbo_stream

    assert_response :not_found
  end

  test 'connecting issues a pending link' do
    post telegram_link_path, as: :turbo_stream

    assert_response :success
    assert_not_nil TelegramLink.of(@reader).token_digest
    assert_not_predicate TelegramLink.of(@reader), :active?
  end

  test 'connecting answers with the link to the bot inside the card' do
    post telegram_link_path, as: :turbo_stream

    assert_select "turbo-stream[action=replace][target='notification-settings-card'] a[href^='https://t.me/baka_test_bot?start=']"
  end

  test 'the link in the card carries the issued token' do
    post telegram_link_path, as: :turbo_stream
    token = response.body[/start=([\w-]+)/, 1]

    assert_equal Digest::SHA256.hexdigest(token), TelegramLink.of(@reader).token_digest
  end

  test 'a connected reader is not given a new link' do
    link = active_link(@reader)

    post telegram_link_path, as: :turbo_stream

    assert_nil link.reload.token_digest
    assert_predicate link, :active?
  end

  test 'disconnecting revokes the link' do
    active_link(@reader)

    delete telegram_link_path, as: :turbo_stream

    assert_response :success
    assert_not_predicate TelegramLink.of(@reader), :active?
  end

  test 'disconnecting offers to connect again' do
    active_link(@reader)

    delete telegram_link_path, as: :turbo_stream

    assert_select "#notification-settings-card form[action='#{telegram_link_path}'] button", text: 'Підключити Telegram'
  end

  test 'disconnecting without a link is harmless' do
    delete telegram_link_path, as: :turbo_stream

    assert_response :success
  end
end
