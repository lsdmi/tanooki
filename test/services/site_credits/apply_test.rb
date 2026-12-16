# frozen_string_literal: true

require 'test_helper'

module SiteCredits
  class ApplyTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_one)
      @user.update!(site_credits: 2)
      @user.site_credit_ledger_entries.delete_all
    end

    test 'grants credits and writes ledger' do
      result = Apply.call(user: @user, delta: 3, reason: 'bmc_grant')

      assert result.ok
      assert_equal 5, @user.reload.site_credits
      assert_equal [3, 'bmc_grant'], ledger_delta_and_reason
    end

    test 'spend fails when balance too low' do
      @user.update!(site_credits: 0)
      result = Apply.call(user: @user, delta: -1, reason: 'spend_feature_request')

      assert_not result.ok
      assert_equal 0, @user.reload.site_credits
      assert_equal 0, @user.site_credit_ledger_entries.count
    end

    test 'bmc refund clamps at zero' do
      @user.update!(site_credits: 0)
      result = Apply.call(user: @user, delta: -1, reason: 'bmc_refund', clamp_at_zero: true)

      assert result.ok
      assert_nil result.entry
      assert_equal 0, @user.reload.site_credits
    end

    test 'bmc refund subtracts one when balance positive' do
      result = Apply.call(user: @user, delta: -1, reason: 'bmc_refund', clamp_at_zero: true)

      assert result.ok
      assert_equal 1, @user.reload.site_credits
      assert_equal(-1, result.entry.delta)
    end

    test 'concurrent spend allows only one success' do
      @user.update!(site_credits: 1)
      results = parallel_spends(2)

      assert_equal 1, results.count(&:ok)
      assert_equal(1, results.count { |r| !r.ok })
      assert_equal [0, 1], [@user.reload.site_credits, spend_ledger_count]
    end

    private

    def ledger_delta_and_reason
      entry = @user.site_credit_ledger_entries.last
      [entry.delta, entry.reason]
    end

    def parallel_spends(count)
      threads = Array.new(count) do
        Thread.new { Apply.call(user: User.find(@user.id), delta: -1, reason: 'spend_feature_request') }
      end
      threads.each(&:join)
      threads.map(&:value)
    end

    def spend_ledger_count
      @user.site_credit_ledger_entries.where(reason: 'spend_feature_request').count
    end
  end
end
