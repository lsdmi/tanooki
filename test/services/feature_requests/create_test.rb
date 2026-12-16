# frozen_string_literal: true

require 'test_helper'

module FeatureRequests
  class CreateTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_two)
      @user.update!(site_credits: 1)
    end

    test 'spends one credit and creates a submitted idea' do
      result = Create.call(user: @user, title: 'Темна тема', description: 'Для нічного читання')
      entry = @user.reload.site_credit_ledger_entries.last

      assert result.ok
      assert_equal [0, true], [@user.site_credits, result.feature_request.submitted?]
      assert_equal([-1, 'spend_feature_request', result.feature_request],
                   [entry.delta, entry.reason, entry.reference])
    end

    test 'rejects when there are no credits' do
      @user.update!(site_credits: 0)

      result = Create.call(user: @user, title: 'Ідея', description: 'Опис')

      assert_not result.ok
      assert_equal 0, FeatureRequest.where(user: @user).count
    end

    test 'a double submit under the lock spends only one credit' do
      @user.update!(site_credits: 1)
      results = []

      threads = Array.new(2) do
        Thread.new do
          results << Create.call(user: User.find(@user.id), title: 'Паралель', description: 'Один кредит')
        end
      end
      threads.each(&:join)

      assert_equal 1, results.count(&:ok)
      assert_equal 1, FeatureRequest.where(user: @user).count
      assert_equal 0, @user.reload.site_credits
    end

    test 'invalid title does not spend a credit' do
      result = Create.call(user: @user, title: '', description: 'Опис')

      assert_not result.ok
      assert_equal 1, @user.reload.site_credits
    end
  end
end
