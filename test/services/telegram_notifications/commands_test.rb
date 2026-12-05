# frozen_string_literal: true

require 'test_helper'

module TelegramNotifications
  class CommandsTest < ActiveSupport::TestCase
    include TelegramBotHelper

    setup do
      configure_bot
      @user = users(:user_two)
      @api = FakeApi.new
    end

    teardown { unconfigure_bot }

    test 'start with a valid token links the chat and confirms it' do
      token = Linking.issue(@user)

      handle_update(text_update("/start #{token}"))

      assert_equal 555, TelegramLink.of(@user).chat_id
      assert_includes @api.sent.sole[:text], 'Готово'
    end

    test 'start with a bad token explains and links nothing' do
      Linking.issue(@user)

      handle_update(text_update('/start nope'))

      assert_nil TelegramLink.of(@user).chat_id
      assert_includes @api.sent.sole[:text], 'недійсне або застаріло'
    end

    test 'stop unlinks and points back to the profile' do
      active_link(@user, chat_id: 555)

      handle_update(text_update('/stop'))

      assert_nil TelegramLink.of(@user).reload.chat_id
      assert_includes @api.sent.sole[:text], 'href="https://baka.in.ua/studio?tab=profile#notifications"'
    end

    test 'start without a token points to the site' do
      handle_update(text_update('/start'))

      assert_includes @api.sent.sole[:text], 'налаштування профілю'
      assert_includes @api.sent.sole[:text], 'href="https://baka.in.ua/studio?tab=profile#notifications"'
    end

    test 'start addressed to the bot by name still works' do
      token = Linking.issue(@user)

      handle_update(text_update("/start@baka_test_bot #{token}"))

      assert_predicate TelegramLink.of(@user), :active?
    end

    test 'stop unlinks the chat' do
      Linking.confirm(token: Linking.issue(@user), chat_id: 555)

      handle_update(text_update('/stop'))

      assert_not_predicate TelegramLink.of(@user), :active?
      assert_includes @api.sent.sole[:text], 'вимкнено'
    end

    test 'stop from an unlinked chat says so' do
      handle_update(text_update('/stop'))

      assert_includes @api.sent.sole[:text], 'не були підключені'
    end

    test 'blocking the bot unlinks the chat quietly' do
      Linking.confirm(token: Linking.issue(@user), chat_id: 555)

      handle_update('my_chat_member' => { 'chat' => { 'id' => 555, 'type' => 'private' },
                                          'new_chat_member' => { 'status' => 'kicked' } })

      assert_not_predicate TelegramLink.of(@user), :active?
      assert_empty @api.sent
    end

    test 'group chats are ignored' do
      token = Linking.issue(@user)

      handle_update('message' => { 'chat' => { 'id' => -9, 'type' => 'group' }, 'text' => "/start #{token}" })

      assert_nil TelegramLink.of(@user).chat_id
      assert_empty @api.sent
    end

    test 'other text is ignored' do
      handle_update(text_update('привіт'))

      assert_empty @api.sent
    end

    test 'a reply the reader can no longer receive does not raise' do
      @api = FakeApi.new([telegram_error(403)])

      assert_nothing_raised { handle_update(text_update('/stop')) }
    end

    private

    def text_update(text)
      { 'message' => { 'chat' => { 'id' => 555, 'type' => 'private' }, 'text' => text } }
    end

    def handle_update(update)
      with_bot_api(@api) { Commands.call(update) }
    end
  end
end
