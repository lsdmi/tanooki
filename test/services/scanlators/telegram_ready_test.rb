# frozen_string_literal: true

require 'test_helper'

module Scanlators
  class TelegramReadyTest < ActiveSupport::TestCase
    include TelegramBotHelper

    setup do
      @scanlator = scanlators(:one)
      @scanlator.update_columns(telegram_id: 'team_channel', telegram_ready_at: nil)
      ScanlatorChapterPost.delete_all
      ENV['TELEGRAM_KEY'] = 'test-key'
      Rails.cache.delete('telegram_digests/bot_id')
    end

    teardown do
      ENV.delete('TELEGRAM_KEY')
      Rails.cache.delete('telegram_digests/bot_id')
    end

    test 'marks the team ready and stamps live chapters when the bot can post' do
      with_bot(admin_api) { TelegramReady.call(@scanlator) }

      assert_not_nil @scanlator.reload.telegram_ready_at
      assert ScanlatorChapterPost.exists?(scanlator: @scanlator, chapter: chapters(:one))
    end

    test 'leaves the team waiting when the bot is not an admin' do
      with_bot(member_api) { TelegramReady.call(@scanlator) }

      assert_nil @scanlator.reload.telegram_ready_at
      assert_not ScanlatorChapterPost.exists?(scanlator: @scanlator, chapter: chapters(:one))
    end

    test 'an invite hash never becomes ready' do
      @scanlator.update_column(:telegram_id, '+pJ53S0W8CHhhNzdi')

      with_bot(admin_api) { TelegramReady.call(@scanlator) }

      assert_nil @scanlator.reload.telegram_ready_at
    end

    test 'a Telegram timeout leaves the team waiting for the next check' do
      with_bot(timeout_api) do
        assert_equal :retry_later, TelegramReady.call(@scanlator)
      end

      assert_nil @scanlator.reload.telegram_ready_at
    end

    test 'refresh stops after a Telegram timeout instead of failing the sweep' do
      other = scanlators(:two)
      other.update_columns(telegram_id: 'other_channel', telegram_ready_at: nil)
      checked = []

      with_bot(timeout_api(checked)) { TelegramReady.refresh_waiting }

      assert_equal 1, checked.size
      assert_nil @scanlator.reload.telegram_ready_at
      assert_nil other.reload.telegram_ready_at
    end

    test 'a rate limit leaves the team waiting for the next check' do
      with_bot(rate_limited_api) do
        assert_equal :retry_later, TelegramReady.call(@scanlator)
      end

      assert_nil @scanlator.reload.telegram_ready_at
    end

    private

    def with_bot(api, &)
      TelegramBot.stub(:client, Struct.new(:api).new(api), &)
    end

    def admin_api
      api = Object.new
      api.define_singleton_method(:get_me) { Struct.new(:id).new(42) }
      api.define_singleton_method(:get_chat_member) do |**|
        Struct.new(:status, :can_post_messages).new('administrator', true)
      end
      api
    end

    def member_api
      api = Object.new
      api.define_singleton_method(:get_me) { Struct.new(:id).new(42) }
      api.define_singleton_method(:get_chat_member) do |**|
        Struct.new(:status, :can_post_messages).new('member', false)
      end
      api
    end

    def timeout_api(checked = [])
      api = Object.new
      api.define_singleton_method(:get_me) { Struct.new(:id).new(42) }
      api.define_singleton_method(:get_chat_member) do |**|
        checked << true
        raise Faraday::ConnectionFailed, 'Net::OpenTimeout'
      end
      api
    end

    def rate_limited_api
      error = telegram_error(429, description: 'Too Many Requests: retry after 49')
      api = Object.new
      api.define_singleton_method(:get_me) { Struct.new(:id).new(42) }
      api.define_singleton_method(:get_chat_member) { |**| raise error }
      api
    end
  end
end
