# frozen_string_literal: true

require 'test_helper'

module Buymeacoffee
  class ProcessEventTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_two)
      @user.update!(email: 'supporter@example.com', site_credits: 0, buymeacoffee_tier: nil)
      ENV.delete('BUYMEACOFFEE_FEATURE_REQUEST_MIN_CAD')
      ENV.delete('BUYMEACOFFEE_CURRENCY')
    end

    teardown do
      ENV.delete('BUYMEACOFFEE_CURRENCY')
    end

    test 'a donation from a matching email grants one credit' do
      outcome = process(donation('e1', email: 'SUPPORTER@example.com'))

      assert_equal :matched, outcome
      assert_equal 1, @user.reload.site_credits
      assert_equal 'matched', BuymeacoffeeEvent.find_by!(external_event_id: 'e1').status
    end

    test 'a repeated delivery of the same event grants nothing more' do
      process(donation('e1', email: @user.email))

      assert_equal :duplicate, process(donation('e1', email: @user.email))
      assert_equal 1, @user.reload.site_credits
    end

    test 'a donation from an unknown email is stored as unmatched' do
      assert_equal :unmatched, process(donation('e2', email: 'nobody@example.com'))

      assert_equal 0, @user.reload.site_credits
      assert_nil BuymeacoffeeEvent.find_by!(external_event_id: 'e2').user_id
    end

    test 'a donation below the minimum or in another currency does not grant a credit' do
      assert_equal :unmatched, process(donation('e3', email: @user.email, amount: '4.99'))
      assert_equal :unmatched, process(donation('e4', email: @user.email, currency: 'USD'))

      assert_equal 0, @user.reload.site_credits
    end

    test 'a refund takes one credit back' do
      process(donation('e5', email: @user.email))

      assert_equal :refunded, process(refund('e6', email: @user.email))
      assert_equal 0, @user.reload.site_credits
    end

    test 'a later donation from a previously bound BMC email grants to that user' do
      event = BuymeacoffeeEvent.create!(
        external_event_id: 'bound-don-1', event_type: 'donation.created', status: :unmatched,
        amount_cents: 500, currency: 'CAD', supporter_email: 'bmc-other@example.com', payload: {}
      )
      BindEvent.call(event:, user: @user)

      outcome = process(donation('e9', email: 'BMC-Other@example.com'))

      assert_equal :matched, outcome
      assert_equal 2, @user.reload.site_credits
      assert_equal @user.id, BuymeacoffeeEvent.find_by!(external_event_id: 'e9').user_id
    end

    test 'a refund from a previously bound BMC email takes the credit from that user' do
      event = BuymeacoffeeEvent.create!(
        external_event_id: 'bound-don-2', event_type: 'donation.created', status: :unmatched,
        amount_cents: 500, currency: 'CAD', supporter_email: 'bmc-refund@example.com', payload: {}
      )
      BindEvent.call(event:, user: @user)

      assert_equal :refunded, process(refund('e10', email: 'bmc-refund@example.com'))
      assert_equal 0, @user.reload.site_credits
    end

    test 'a matching Baka email still wins over an older bind of the same BMC email' do
      other = users(:user_one)
      other.update!(site_credits: 0)
      BuymeacoffeeEvent.create!(
        external_event_id: 'bound-don-3', event_type: 'donation.created', status: :matched,
        amount_cents: 500, currency: 'CAD', supporter_email: @user.email, user: other, payload: {}
      )

      process(donation('e11', email: @user.email))

      assert_equal 1, @user.reload.site_credits
      assert_equal 0, other.reload.site_credits
    end

    test 'a refund never takes the balance below zero' do
      assert_equal :refunded, process(refund('e7', email: @user.email))
      assert_equal 0, @user.reload.site_credits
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
  end
end
