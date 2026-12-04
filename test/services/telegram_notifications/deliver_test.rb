# frozen_string_literal: true

require 'test_helper'

module TelegramNotifications
  class DeliverTest < ActiveSupport::TestCase
    include NotificationReadersHelper
    include TelegramBotHelper

    setup do
      configure_bot
      @reader = users(:user_two)
      @link = active_link(@reader)
    end

    teardown { unconfigure_bot }

    test 'sends the digest to the chat and moves past it' do
      create_notification(@reader, chapters(:one))
      newest = create_notification(@reader, chapters(:two))
      api = FakeApi.new

      result = with_bot_api(api) { Deliver.call(@link) }

      assert_equal :sent, result
      assert_equal [4242], api.sent.pluck(:chat_id)
      assert_equal newest.id, @link.reload.last_notification_id
    end

    test 'sends nothing when nothing is new' do
      api = FakeApi.new

      assert_equal :empty, with_bot_api(api) { Deliver.call(@link) }
      assert_empty api.sent
    end

    test 'a second run does not repeat the digest' do
      create_notification(@reader, chapters(:one))
      api = FakeApi.new

      with_bot_api(api) { 2.times { Deliver.call(@link) } }

      assert_equal 1, api.sent.size
    end

    test 'a failed send keeps the digest for the next run' do
      create_notification(@reader, chapters(:one))
      api = FakeApi.new([telegram_error(500)])

      assert_raises(Telegram::Bot::Exceptions::ResponseError) { with_bot_api(api) { Deliver.call(@link) } }
      assert_equal 0, @link.reload.last_notification_id
    end

    test 'a blocked bot revokes the link' do
      create_notification(@reader, chapters(:one))
      api = FakeApi.new([telegram_error(403)])

      assert_equal :revoked, with_bot_api(api) { Deliver.call(@link) }
      assert_not_predicate @link.reload, :active?
    end
  end
end
