# frozen_string_literal: true

require 'test_helper'

module FeatureRequests
  class UpdateStatusTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_two)
      @user.update!(feature_request_credits: 0)
      @idea = FeatureRequest.create!(user: @user, title: 'Темна тема', description: 'Для нічного читання')
    end

    test 'accepts an idea without refunding a credit' do
      result = UpdateStatus.call(feature_request: @idea, status: :accepted)

      assert result.ok
      assert_predicate @idea.reload, :accepted?
      assert_equal 0, @user.reload.feature_request_credits
    end

    test 'accept sets decided_at' do
      UpdateStatus.call(feature_request: @idea, status: :accepted)

      assert_not_nil @idea.reload.decided_at
    end

    test 'decline without a reason fails' do
      result = UpdateStatus.call(feature_request: @idea, status: :declined, admin_note: '')

      assert_not result.ok
      assert_predicate @idea.reload, :submitted?
      assert_equal 0, @user.reload.feature_request_credits
    end

    test 'decline refunds one credit' do
      result = UpdateStatus.call(
        feature_request: @idea, status: :declined, admin_note: 'Поза напрямом розвитку'
      )

      assert result.ok
      assert_predicate @idea.reload, :declined?
      assert_equal 1, @user.reload.feature_request_credits
    end

    test 'decline stores the admin note' do
      UpdateStatus.call(feature_request: @idea, status: :declined, admin_note: 'Поза напрямом розвитку')

      assert_equal 'Поза напрямом розвитку', @idea.reload.admin_note
    end

    test 'saving declined again does not refund a second credit' do
      UpdateStatus.call(feature_request: @idea, status: :declined, admin_note: 'Ні')
      UpdateStatus.call(feature_request: @idea.reload, status: :declined, admin_note: 'Ні, інша причина')

      assert_equal 1, @user.reload.feature_request_credits
      assert_equal 'Ні, інша причина', @idea.reload.admin_note
    end

    test 'rejects an unknown status' do
      result = UpdateStatus.call(feature_request: @idea, status: :submitted)

      assert_not result.ok
      assert_equal UpdateStatus::INVALID_STATUS, result.error
    end
  end
end
