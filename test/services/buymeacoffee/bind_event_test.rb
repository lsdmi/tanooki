# frozen_string_literal: true

require 'test_helper'

module Buymeacoffee
  class BindEventTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_two)
      @user.update!(feature_request_credits: 0, buymeacoffee_tier: nil)
    end

    test 'binds an unmatched CAD donation and grants one credit' do
      event = unmatched_donation(currency: 'CAD', amount_cents: 500)

      result = BindEvent.call(event:, user: @user)

      assert result.ok
      assert_predicate event.reload, :matched?
      assert_equal 1, @user.reload.feature_request_credits
    end

    test 'bound event points at the user' do
      event = unmatched_donation(currency: 'CAD', amount_cents: 500)

      BindEvent.call(event:, user: @user)

      assert_equal @user.id, event.reload.user_id
    end

    test 'binds a USD donation without granting a credit' do
      event = unmatched_donation(currency: 'USD', amount_cents: 500)

      result = BindEvent.call(event:, user: @user)

      assert result.ok
      assert_predicate event.reload, :matched?
      assert_equal 0, @user.reload.feature_request_credits
    end

    test 'refuses to bind a matched event' do
      event = unmatched_donation(currency: 'CAD', amount_cents: 500)
      event.update!(status: :matched, user: @user)

      result = BindEvent.call(event:, user: @user)

      assert_not result.ok
      assert_equal 0, @user.reload.feature_request_credits
    end

    test 'binds unmatched membership and grants period credits' do
      event = membership_event

      result = BindEvent.call(event:, user: @user)

      assert result.ok
      assert_equal 1, @user.reload.feature_request_credits
      assert_equal 'supporter', @user.buymeacoffee_tier
    end

    private

    def unmatched_donation(currency:, amount_cents:)
      BuymeacoffeeEvent.create!(
        external_event_id: "bind-don-#{currency}-#{amount_cents}-#{SecureRandom.hex(4)}",
        event_type: 'donation.created',
        status: :unmatched,
        amount_cents:,
        currency:,
        supporter_email: 'unknown@example.com',
        payload: {}
      )
    end

    def membership_event
      data = { 'membership_level_name' => 'Прихильник', 'duration_type' => 'month',
               'current_period_start' => '2026-12-01' }
      BuymeacoffeeEvent.create!(
        external_event_id: 'bind-mem-1', event_type: 'membership.started', status: :unmatched,
        amount_cents: 500, currency: 'CAD', supporter_email: 'other@example.com',
        payload: { 'data' => data }
      )
    end
  end
end
