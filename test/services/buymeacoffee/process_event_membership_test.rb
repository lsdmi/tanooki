# frozen_string_literal: true

require 'test_helper'

module Buymeacoffee
  class ProcessEventMembershipTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_two)
      @user.update!(email: 'supporter@example.com', feature_request_credits: 0, buymeacoffee_tier: nil)
    end

    test 'a started supporter membership grants one credit for the month' do
      process(membership(id: 'm1', type: 'membership.started', name: 'Прихильник', period: 100))

      assert_equal 'supporter', @user.reload.buymeacoffee_tier
      assert_equal 1, @user.feature_request_credits
    end

    test 'a started patron membership grants two credits for the month' do
      process(membership(id: 'm1b', type: 'membership.started', name: 'Меценат', period: 101))

      assert_equal 'patron', @user.reload.buymeacoffee_tier
      assert_equal 2, @user.feature_request_credits
    end

    test 'a yearly patron membership grants twenty-four credits at once' do
      process(membership(id: 'm1c', type: 'membership.started', name: 'Меценат', period: 102, duration: 'year'))

      assert_equal 24, @user.reload.feature_request_credits
    end

    test 'an updated membership for the same period does not grant again' do
      process(membership(id: 'm5', type: 'membership.started', name: 'Прихильник', period: 200))
      process(membership(id: 'm6', type: 'membership.updated', name: 'Прихильник', period: 200))

      assert_equal 1, @user.reload.feature_request_credits
    end

    test 'an updated membership for a new period grants renewal credits' do
      process(membership(id: 'm7', type: 'membership.started', name: 'Прихильник', period: 300))
      process(membership(id: 'm8', type: 'membership.updated', name: 'Прихильник', period: 301))

      assert_equal 2, @user.reload.feature_request_credits
    end

    test 'an unknown level name does not change the tier or grant credits' do
      process(membership(id: 'm2', type: 'membership.updated', name: 'Basic', period: 400))

      assert_nil @user.reload.buymeacoffee_tier
      assert_equal 0, @user.feature_request_credits
    end

    test 'a cancelled membership clears the tier and keeps credits already granted' do
      Buymeacoffee::ProcessEvent.call(
        { 'event_id' => 'e8', 'type' => 'donation.created',
          'data' => { 'supporter_email' => @user.email, 'amount' => '5', 'currency' => 'CAD' } }
      )
      process(membership(id: 'm3', type: 'membership.started', name: 'Прихильник', period: 500))
      process(membership(id: 'm4', type: 'membership.cancelled', name: 'Прихильник', period: 500))

      assert_nil @user.reload.buymeacoffee_tier
      assert_equal 2, @user.feature_request_credits
    end

    private

    def process(payload)
      Buymeacoffee::ProcessEvent.call(payload)
    end

    def membership(id:, type:, name:, period:, duration: 'month')
      { 'event_id' => id, 'type' => type,
        'data' => { 'supporter_email' => @user.email, 'membership_level_name' => name,
                    'duration_type' => duration, 'current_period_start' => period } }
    end
  end
end
