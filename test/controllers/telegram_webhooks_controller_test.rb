# frozen_string_literal: true

require 'test_helper'

class TelegramWebhooksControllerTest < ActionDispatch::IntegrationTest
  include TelegramBotHelper

  setup do
    configure_bot
    @user = users(:user_two)
    @api = FakeApi.new
  end

  teardown { unconfigure_bot }

  test 'an unconfigured bot has no webhook' do
    unconfigure_bot

    post_update(start_update('x'))

    assert_response :not_found
  end

  test 'a call without the secret is refused' do
    post_update(start_update('x'), secret: nil)

    assert_response :unauthorized
  end

  test 'a call with a wrong secret is refused' do
    post_update(start_update('x'), secret: 'guess')

    assert_response :unauthorized
  end

  test 'a refused call changes nothing' do
    token = TelegramNotifications::Linking.issue(@user)

    post_update(start_update(token), secret: 'guess')

    assert_nil TelegramLink.of(@user).chat_id
  end

  test 'a genuine start links the chat' do
    token = TelegramNotifications::Linking.issue(@user)

    post_update(start_update(token))

    assert_response :ok
    assert_equal 555, TelegramLink.of(@user).chat_id
  end

  test 'a genuine start is answered in the chat' do
    token = TelegramNotifications::Linking.issue(@user)

    post_update(start_update(token))

    assert_equal [555], @api.sent.pluck(:chat_id)
  end

  test 'updates the bot does not handle are acknowledged' do
    post_update({ 'update_id' => 1, 'edited_message' => {} })

    assert_response :ok
  end

  private

  def start_update(token)
    { 'update_id' => 1, 'message' => { 'chat' => { 'id' => 555, 'type' => 'private' }, 'text' => "/start #{token}" } }
  end

  def post_update(update, secret: TelegramBotHelper::SECRET)
    headers = { 'Content-Type' => 'application/json' }
    headers['X-Telegram-Bot-Api-Secret-Token'] = secret if secret
    with_bot_api(@api) { post telegram_webhook_path, params: update.to_json, headers: }
  end
end
