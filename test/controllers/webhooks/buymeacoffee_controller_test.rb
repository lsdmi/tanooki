# frozen_string_literal: true

require 'test_helper'

module Webhooks
  class BuymeacoffeeControllerTest < ActionDispatch::IntegrationTest
    SECRET = 'whsec_controller'

    setup do
      @user = users(:user_two)
      @user.update!(email: 'supporter@example.com', feature_request_credits: 0)
      ENV['BUYMEACOFFEE_WEBHOOK_SECRET'] = SECRET
    end

    teardown { ENV.delete('BUYMEACOFFEE_WEBHOOK_SECRET') }

    test 'an unconfigured webhook answers not found' do
      ENV.delete('BUYMEACOFFEE_WEBHOOK_SECRET')

      post_event(donation('c1'), signature: sign(donation('c1')))

      assert_response :not_found
    end

    test 'a call with a wrong signature is refused and changes nothing' do
      post_event(donation('c2'), signature: 'deadbeef')

      assert_response :unauthorized
      assert_equal 0, @user.reload.feature_request_credits
      assert_equal 0, BuymeacoffeeEvent.count
    end

    test 'a signed donation grants a credit' do
      post_event(donation('c3'), signature: sign(donation('c3')))

      assert_response :ok
      assert_equal 1, @user.reload.feature_request_credits
    end

    test 'a redelivered signed donation is acknowledged without a second credit' do
      2.times { post_event(donation('c4'), signature: sign(donation('c4'))) }

      assert_response :ok
      assert_equal 1, @user.reload.feature_request_credits
    end

    test 'a signed body that is not JSON is a bad request' do
      body = 'not json'
      post_event(body, signature: sign(body))

      assert_response :bad_request
    end

    test 'a signed event without event_id is a bad request' do
      body = { 'type' => 'donation.created', 'data' => {} }.to_json
      post_event(body, signature: sign(body))

      assert_response :bad_request
    end

    private

    def donation(event_id)
      { 'event_id' => event_id, 'type' => 'donation.created',
        'data' => { 'supporter_email' => @user.email, 'amount' => '5', 'currency' => 'CAD' } }.to_json
    end

    def sign(body)
      OpenSSL::HMAC.hexdigest('SHA256', SECRET, body)
    end

    def post_event(body, signature:)
      headers = { 'Content-Type' => 'application/json', 'X-Signature-Sha256' => signature }
      post webhooks_buymeacoffee_path, params: body, headers:
    end
  end
end
