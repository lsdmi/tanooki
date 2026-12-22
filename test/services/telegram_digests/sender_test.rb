# frozen_string_literal: true

require 'test_helper'

module TelegramDigests
  class SenderTest < ActiveSupport::TestCase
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
  end
end
