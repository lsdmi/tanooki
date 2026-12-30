# frozen_string_literal: true

require 'test_helper'

module AdsFree
  class PurchaseTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_two)
      @user.update!(site_credits: 1, buymeacoffee_tier: nil, ads_free_until: nil)
    end

    test 'spends one credit and opens a twelve-month pass' do
      freeze_time do
        result = Purchase.call(user: @user)

        assert result.ok
        assert_equal 12.months.from_now.to_i, @user.reload.ads_free_until.to_i
        assert_equal [0, -1, 'spend_ads_free'], spent_pass
      end
    end

    test 'stacks twelve months onto a live pass' do
      live_until = 2.months.from_now.change(usec: 0)
      @user.update!(ads_free_until: live_until)

      result = Purchase.call(user: @user)

      assert result.ok
      assert_equal (live_until + 12.months).to_i, @user.reload.ads_free_until.to_i
    end

    test 'starts a new year when the previous pass has expired' do
      @user.update!(ads_free_until: 1.day.ago)

      freeze_time do
        Purchase.call(user: @user)

        assert_equal 12.months.from_now.to_i, @user.reload.ads_free_until.to_i
      end
    end

    test 'refuses purchase without a credit' do
      @user.update!(site_credits: 0)

      result = Purchase.call(user: @user)

      assert_not result.ok
      assert_nil @user.reload.ads_free_until
      assert_equal 0, SiteCreditLedgerEntry.where(user: @user, reason: 'spend_ads_free').count
    end

    test 'refuses purchase while supporter membership is active' do
      assert_membership_blocks_purchase('supporter')
    end

    test 'refuses purchase while patron membership is active' do
      assert_membership_blocks_purchase('patron')
    end

    test 'a double submit under the lock spends only one credit' do
      results = []

      threads = Array.new(2) do
        Thread.new { results << Purchase.call(user: User.find(@user.id)) }
      end
      threads.each(&:join)

      assert_equal 1, results.count(&:ok)
      assert_equal 0, @user.reload.site_credits
      assert_equal 1, SiteCreditLedgerEntry.where(user: @user, reason: 'spend_ads_free').count
    end

    private

    def spent_pass
      entry = SiteCreditLedgerEntry.where(user: @user).order(:id).last
      [@user.site_credits, entry.delta, entry.reason]
    end

    def assert_membership_blocks_purchase(tier)
      @user.update!(buymeacoffee_tier: tier)

      result = Purchase.call(user: @user)

      assert_not result.ok
      assert_equal 1, @user.reload.site_credits
      assert_nil @user.ads_free_until
    end
  end
end
