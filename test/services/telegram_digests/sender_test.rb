# frozen_string_literal: true

require 'test_helper'

module TelegramDigests
  class SenderTest < ActiveSupport::TestCase
    include TelegramBotHelper

    teardown do
      ENV.delete('TELEGRAM_CHAT_ID')
    end

    test 'chat_id defaults to production channel' do
      assert_equal '@bakaInUa', Sender.chat_id
    end

    test 'public bot handle is the digest bot teams add as channel admin' do
      assert_equal 'BakaInUaBot', TelegramDigests::BOT_USERNAME
      assert_equal 'https://t.me/BakaInUaBot', TelegramDigests.bot_url
    end

    test 'chat_id uses TELEGRAM_CHAT_ID when set' do
      ENV['TELEGRAM_CHAT_ID'] = '@bakaTgTest'

      assert_equal '@bakaTgTest', Sender.chat_id
    end

    test 'sends to the chat it is given' do
      sent = []
      api = Object.new
      api.define_singleton_method(:send_message) { |**params| sent << params }

      TelegramBot.stub(:client, Struct.new(:api).new(api)) { Sender.call('<b>hi</b>', chat_id: '@ops') }

      assert_equal [{ chat_id: '@ops', text: '<b>hi</b>', parse_mode: 'HTML' }], sent
    end

    test 'can disable the link preview' do
      sent = []
      api = Object.new
      api.define_singleton_method(:send_message) { |**params| sent << params }

      TelegramBot.stub(:client, Struct.new(:api).new(api)) do
        Sender.call('<b>hi</b>', chat_id: '@ops', disable_preview: true)
      end

      assert_equal '{"is_disabled":true}', sent.sole[:link_preview_options].to_json
    end

    test 'can attach an inline read button' do
      sent = []
      api = Object.new
      api.define_singleton_method(:send_message) { |**params| sent << params }
      button = Telegram::Bot::Types::InlineKeyboardButton.new(text: 'Читати', url: 'https://baka.in.ua/chapters/one')
      markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: [[button]])

      TelegramBot.stub(:client, Struct.new(:api).new(api)) do
        Sender.call('<b>hi</b>', chat_id: '@ops', reply_markup: markup)
      end

      assert_equal 'Читати', sent.sole[:reply_markup].inline_keyboard.sole.sole.text
    end

    test 'does not retry a missing chat' do
      attempts = 0
      missing = telegram_error(400, description: 'Bad Request: chat not found')
      api = Object.new
      api.define_singleton_method(:send_message) do |**|
        attempts += 1
        raise missing
      end

      error = assert_raises(Telegram::Bot::Exceptions::ResponseError) do
        TelegramBot.stub(:client, Struct.new(:api).new(api)) { Sender.call('<b>hi</b>', chat_id: '@missing') }
      end

      assert_equal 1, attempts
      assert TelegramDigests.channel_unavailable?(error)
    end

    test 'retries a Telegram outage' do
      attempts = 0
      outage = telegram_error(500)
      api = Object.new
      api.define_singleton_method(:send_message) do |**|
        attempts += 1
        raise outage if attempts < 3
      end
      sender = Sender.new('<b>hi</b>', chat_id: '@ops')

      sender.stub(:sleep, nil) do
        TelegramBot.stub(:client, Struct.new(:api).new(api)) { sender.call }
      end

      assert_equal 3, attempts
    end
  end
end
