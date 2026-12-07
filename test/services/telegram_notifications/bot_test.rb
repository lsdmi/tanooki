# frozen_string_literal: true

require 'test_helper'

module TelegramNotifications
  class BotTest < ActiveSupport::TestCase
    include TelegramBotHelper

    setup { configure_bot }
    teardown { unconfigure_bot }

    test 'is configured only with token and webhook secret' do
      assert_predicate Bot, :configured?

      ENV.delete('TELEGRAM_NOTIFY_WEBHOOK_SECRET')

      assert_not_predicate Bot, :configured?

      configure_bot
      ENV.delete('TELEGRAM_NOTIFY_BOT_TOKEN')

      assert_not_predicate Bot, :configured?
    end

    test 'the deep link opens the bot with the token' do
      assert_equal 'https://t.me/baka_test_bot?start=abc', Bot.deep_link('abc')
    end

    test 'the username is public and needs no setting' do
      ENV.delete('TELEGRAM_NOTIFY_BOT_USERNAME')

      assert_equal 'bakachytalnia_bot', Bot.username
      assert_predicate Bot, :configured?
    end

    test 'sends HTML without a link preview' do
      api = FakeApi.new
      with_bot_api(api) { Bot.deliver(7, '<b>hi</b>') }

      params = api.sent.sole

      assert_equal({ chat_id: 7, text: '<b>hi</b>', parse_mode: 'HTML' }, params.except(:link_preview_options))
      # The gem JSON-encodes only its own types; a plain Hash would reach Telegram as form fields and be ignored.
      assert_equal '{"is_disabled":true}', params[:link_preview_options].to_json
    end

    test 'a 429 waits and tries once more' do
      api = FakeApi.new([telegram_error(429, parameters: { retry_after: 2 })])
      Bot.stub(:sleep, nil) { with_bot_api(api) { Bot.deliver(7, 'hi') } }

      assert_equal 1, api.sent.size
    end

    test 'a second 429 is raised' do
      api = FakeApi.new([telegram_error(429), telegram_error(429)])

      assert_raises(Telegram::Bot::Exceptions::ResponseError) do
        Bot.stub(:sleep, nil) { with_bot_api(api) { Bot.deliver(7, 'hi') } }
      end
    end

    test 'other errors are raised at once' do
      api = FakeApi.new([telegram_error(400)])

      assert_raises(Telegram::Bot::Exceptions::ResponseError) { with_bot_api(api) { Bot.deliver(7, 'hi') } }
    end
  end
end
