# frozen_string_literal: true

require 'test_helper'

module Buymeacoffee
  class ProcessEventTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_two)
      @user.update!(email: 'supporter@example.com', feature_request_credits: 0, buymeacoffee_tier: nil)
      ENV['BUYMEACOFFEE_TIER_SUPPORTER_ID'] = 'lvl-sup'
      ENV['BUYMEACOFFEE_TIER_PATRON_ID'] = 'lvl-pat'
      ENV.delete('BUYMEACOFFEE_FEATURE_REQUEST_MIN_CAD')
    end

    teardown do
      ENV.delete('BUYMEACOFFEE_TIER_SUPPORTER_ID')
      ENV.delete('BUYMEACOFFEE_TIER_PATRON_ID')
    end

    test 'a donation from a matching email grants one credit' do
      outcome = process(donation('e1', email: 'SUPPORTER@example.com'))

      assert_equal :matched, outcome
      assert_equal 1, @user.reload.feature_request_credits
      assert_equal 'matched', BuymeacoffeeEvent.find_by!(external_event_id: 'e1').status
    end

    test 'a repeated delivery of the same event grants nothing more' do
      process(donation('e1', email: @user.email))

      assert_equal :duplicate, process(donation('e1', email: @user.email))
      assert_equal 1, @user.reload.feature_request_credits
    end

    test 'a donation from an unknown email is stored as unmatched' do
      assert_equal :unmatched, process(donation('e2', email: 'nobody@example.com'))

      assert_equal 0, @user.reload.feature_request_credits
      assert_nil BuymeacoffeeEvent.find_by!(external_event_id: 'e2').user_id
    end

    test 'a donation below the minimum or in another currency does not grant a credit' do
      assert_equal :unmatched, process(donation('e3', email: @user.email, amount: '4.99'))
      assert_equal :unmatched, process(donation('e4', email: @user.email, currency: 'USD'))

      assert_equal 0, @user.reload.feature_request_credits
    end

    test 'a refund takes one credit back' do
      process(donation('e5', email: @user.email))

      assert_equal :refunded, process(refund('e6', email: @user.email))
      assert_equal 0, @user.reload.feature_request_credits
    end

    test 'a refund never takes the balance below zero' do
      assert_equal :refunded, process(refund('e7', email: @user.email))
      assert_equal 0, @user.reload.feature_request_credits
    end

    test 'a started membership sets the tier from the level id' do
      process(membership('m1', 'membership.started', 'lvl-pat', email: @user.email))

      assert_equal 'patron', @user.reload.buymeacoffee_tier
    end

    test 'an unknown level id does not change the tier' do
      process(membership('m2', 'membership.updated', 'lvl-unknown', email: @user.email))

      assert_nil @user.reload.buymeacoffee_tier
    end

    test 'a cancelled membership clears the tier and keeps credits already granted' do
      process(donation('e8', email: @user.email))
      process(membership('m3', 'membership.started', 'lvl-sup', email: @user.email))
      process(membership('m4', 'membership.cancelled', 'lvl-sup', email: @user.email))

      assert_nil @user.reload.buymeacoffee_tier
      assert_equal 1, @user.feature_request_credits
    end

    test 'an event without event_id is invalid and nothing is stored' do
      assert_equal :invalid, process(donation('', email: @user.email))
      assert_equal 0, BuymeacoffeeEvent.count
    end

    test 'an event type we do not handle is stored as ignored' do
      assert_equal :ignored, process({ 'event_id' => 'x1', 'type' => 'extra_purchase.created', 'data' => {} })
      assert_equal 'ignored', BuymeacoffeeEvent.find_by!(external_event_id: 'x1').status
    end

    private

    def process(payload)
      Buymeacoffee::ProcessEvent.call(payload)
    end

    def donation(event_id, email:, amount: '5', currency: 'CAD')
      { 'event_id' => event_id, 'type' => 'donation.created',
        'data' => { 'supporter_email' => email, 'amount' => amount, 'currency' => currency } }
    end

    def refund(event_id, email:)
      { 'event_id' => event_id, 'type' => 'donation.refunded', 'data' => { 'supporter_email' => email } }
    end

    def membership(event_id, type, level_id, email:)
      { 'event_id' => event_id, 'type' => type,
        'data' => { 'supporter_email' => email, 'membership_level_id' => level_id } }
    end
  end
end
