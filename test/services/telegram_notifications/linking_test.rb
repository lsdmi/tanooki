# frozen_string_literal: true

require 'test_helper'

module TelegramNotifications
  class LinkingTest < ActiveSupport::TestCase
    include NotificationReadersHelper

    setup { @user = users(:user_two) }

    test 'issuing keeps only the digest of the token' do
      token = Linking.issue(@user)
      link = TelegramLink.of(@user)

      assert_equal Digest::SHA256.hexdigest(token), link.token_digest
      assert_not_equal token, link.token_digest
    end

    test 'a token lasts fifteen minutes' do
      Linking.issue(@user)

      assert_in_delta 15.minutes.from_now, TelegramLink.of(@user).token_expires_at, 5
    end

    test 'confirming links the chat and spends the token' do
      token = Linking.issue(@user)

      result = Linking.confirm(token:, chat_id: 555)
      link = TelegramLink.of(@user)

      assert_equal :linked, result.status
      assert_equal [555, nil], [link.chat_id, link.token_digest]
      assert_predicate link, :active?
    end

    test 'a token works once' do
      token = Linking.issue(@user)
      Linking.confirm(token:, chat_id: 555)

      assert_equal :invalid, Linking.confirm(token:, chat_id: 556).status
      assert_equal 555, TelegramLink.of(@user).chat_id
    end

    test 'an expired token is invalid' do
      token = Linking.issue(@user)

      travel_to(16.minutes.from_now) { assert_equal :invalid, Linking.confirm(token:, chat_id: 555).status }
    end

    test 'an unknown or blank token is invalid' do
      assert_equal :invalid, Linking.confirm(token: 'nope', chat_id: 555).status
      assert_equal :invalid, Linking.confirm(token: nil, chat_id: 555).status
    end

    test 'a chat linked to another account is refused' do
      TelegramLink.create!(user: users(:user_one), chat_id: 555, linked_at: Time.current)
      token = Linking.issue(@user)

      assert_equal :chat_taken, Linking.confirm(token:, chat_id: 555).status
      assert_nil TelegramLink.of(@user).chat_id
    end

    test 'a new link starts after the notifications that already exist' do
      newest = create_notification(@user, chapters(:one))
      token = Linking.issue(@user)

      Linking.confirm(token:, chat_id: 555)

      assert_equal newest.id, TelegramLink.of(@user).last_notification_id
    end

    test 'reconnecting keeps the digest position, so notifications not yet announced stay pending' do
      announced = create_notification(@user, chapters(:one))
      Linking.confirm(token: Linking.issue(@user), chat_id: 555)
      create_notification(@user, chapters(:two))
      Linking.revoke(TelegramLink.of(@user))

      Linking.confirm(token: Linking.issue(@user), chat_id: 556)

      assert_equal announced.id, TelegramLink.of(@user).last_notification_id
    end

    test 'revoking clears the chat and records when' do
      Linking.confirm(token: Linking.issue(@user), chat_id: 555)

      Linking.revoke(TelegramLink.of(@user))
      link = TelegramLink.of(@user)

      assert_nil link.chat_id
      assert_not_nil link.revoked_at
      assert_not_predicate link, :active?
    end

    test 'a revoked reader can connect again' do
      Linking.confirm(token: Linking.issue(@user), chat_id: 555)
      Linking.revoke(TelegramLink.of(@user))

      assert_equal :linked, Linking.confirm(token: Linking.issue(@user), chat_id: 555).status
      assert_nil TelegramLink.of(@user).revoked_at
    end

    test 'revoking by chat finds the link' do
      Linking.confirm(token: Linking.issue(@user), chat_id: 555)

      assert Linking.revoke_chat(555)
      assert_nil Linking.revoke_chat(555)
    end
  end
end
