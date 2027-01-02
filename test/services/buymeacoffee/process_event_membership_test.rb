# frozen_string_literal: true

require 'test_helper'

module Buymeacoffee
  class ProcessEventMembershipTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_two)
      @user.update!(email: 'supporter@example.com', site_credits: 0, buymeacoffee_tier: nil)
    end

    test 'a started supporter membership grants one credit for the month' do
      process(membership(id: 'm1', type: 'membership.started', name: 'Прихильник', period: 100))

      assert_equal 'supporter', @user.reload.buymeacoffee_tier
      assert_equal 1, @user.site_credits
    end

    test 'a started patron membership grants two credits for the month' do
      process(membership(id: 'm1b', type: 'membership.started', name: 'Меценат', period: 101))

      assert_equal 'patron', @user.reload.buymeacoffee_tier
      assert_equal 2, @user.site_credits
    end

    test 'a yearly patron membership grants twenty-four credits at once' do
      process(membership(id: 'm1c', type: 'membership.started', name: 'Меценат', period: 102, duration: 'year'))

      assert_equal 24, @user.reload.site_credits
    end

    test 'an updated membership for the same period does not grant again' do
      process(membership(id: 'm5', type: 'membership.started', name: 'Прихильник', period: 200))
      process(membership(id: 'm6', type: 'membership.updated', name: 'Прихильник', period: 200))

      assert_equal 1, @user.reload.site_credits
    end

    test 'an updated membership for a new period grants renewal credits' do
      process(membership(id: 'm7', type: 'membership.started', name: 'Прихильник', period: 300))
      process(membership(id: 'm8', type: 'membership.updated', name: 'Прихильник', period: 301))

      assert_equal 2, @user.reload.site_credits
    end

    test 'an unknown level name does not change the tier or grant credits' do
      process(membership(id: 'm2', type: 'membership.updated', name: 'Basic', period: 400))

      assert_nil @user.reload.buymeacoffee_tier
      assert_equal 0, @user.site_credits
    end

    test 'a renewal from a previously bound BMC email grants the next period to that user' do
      event = BuymeacoffeeEvent.create!(
        external_event_id: 'bound-mem-1', event_type: 'membership.started', status: :unmatched,
        amount_cents: 500, currency: 'CAD', supporter_email: 'bmc-member@example.com',
        payload: { 'data' => { 'membership_level_name' => 'Прихильник', 'duration_type' => 'month',
                               'current_period_start' => 600 } }
      )
      BindEvent.call(event:, user: @user)

      process(membership(id: 'm9', type: 'membership.updated', name: 'Прихильник', period: 601,
                         email: 'bmc-member@example.com'))

      assert_equal 'supporter', @user.reload.buymeacoffee_tier
      assert_equal 2, @user.site_credits
      assert_equal @user.id, BuymeacoffeeEvent.find_by!(external_event_id: 'm9').user_id
    end

    test 'a cancel from a previously bound BMC email clears the tier' do
      event = BuymeacoffeeEvent.create!(
        external_event_id: 'bound-mem-2', event_type: 'membership.started', status: :unmatched,
        amount_cents: 500, currency: 'CAD', supporter_email: 'bmc-cancel@example.com',
        payload: { 'data' => { 'membership_level_name' => 'Прихильник', 'duration_type' => 'month',
                               'current_period_start' => 700 } }
      )
      BindEvent.call(event:, user: @user)

      process(membership(id: 'm10', type: 'membership.cancelled', name: 'Прихильник', period: 700,
                         email: 'bmc-cancel@example.com'))

      assert_nil @user.reload.buymeacoffee_tier
      assert_equal 1, @user.site_credits
    end

    test 'a cancelled membership clears the tier and keeps credits already granted' do
      Buymeacoffee::ProcessEvent.call(
        { 'event_id' => 'e8', 'type' => 'donation.created',
          'data' => { 'supporter_email' => @user.email, 'amount' => '5', 'currency' => 'CAD' } }
      )
      process(membership(id: 'm3', type: 'membership.started', name: 'Прихильник', period: 500))
      process(membership(id: 'm4', type: 'membership.cancelled', name: 'Прихильник', period: 500))

      assert_nil @user.reload.buymeacoffee_tier
      assert_equal 2, @user.site_credits
    end

    private

    def process(payload)
      Buymeacoffee::ProcessEvent.call(payload)
    end

    def membership(id:, type:, name:, period:, **opts)
      { 'event_id' => id, 'type' => type,
        'data' => { 'supporter_email' => opts.fetch(:email, @user.email), 'membership_level_name' => name,
                    'duration_type' => opts.fetch(:duration, 'month'), 'current_period_start' => period } }
    end
  end
end
