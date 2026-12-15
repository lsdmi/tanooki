# frozen_string_literal: true

require 'test_helper'

module Admin
  class BuymeacoffeeEventsControllerTest < ActionDispatch::IntegrationTest
    include Devise::Test::IntegrationHelpers

    setup do
      @admin = users(:user_one)
      @member = users(:user_two)
      @member.update!(feature_request_credits: 0)
      @event = BuymeacoffeeEvent.create!(
        external_event_id: 'admin-bind-1',
        event_type: 'donation.created',
        status: :unmatched,
        amount_cents: 500,
        currency: 'CAD',
        supporter_email: 'stranger@example.com',
        payload: {}
      )
    end

    test 'an admin sees unmatched events' do
      sign_in @admin

      get admin_buymeacoffee_events_url

      assert_response :success
      assert_select 'h2', text: 'donation.created'
    end

    test 'a member cannot open the events list' do
      sign_in @member

      get admin_buymeacoffee_events_url

      assert_redirected_to root_path
    end

    test 'an admin binds an unmatched event to a user email' do
      sign_in @admin

      patch admin_buymeacoffee_event_url(@event),
            params: { buymeacoffee_event: { user_email: @member.email } }

      assert_redirected_to admin_buymeacoffee_events_path
      assert_predicate @event.reload, :matched?
      assert_equal 1, @member.reload.feature_request_credits
    end

    test 'bound event stores the user id' do
      sign_in @admin

      patch admin_buymeacoffee_event_url(@event),
            params: { buymeacoffee_event: { user_email: @member.email } }

      assert_equal @member.id, @event.reload.user_id
    end
  end
end
