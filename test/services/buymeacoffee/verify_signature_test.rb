# frozen_string_literal: true

require 'test_helper'

module Buymeacoffee
  class VerifySignatureTest < ActiveSupport::TestCase
    SECRET = 'whsec_test'
    BODY = '{"event_id":"e1","type":"donation.created"}'

    test 'accepts the HMAC-SHA256 of the raw body under the secret' do
      assert verify(sign(BODY, SECRET))
    end

    test 'rejects a signature made with another secret' do
      assert_not verify(sign(BODY, 'other'))
    end

    test 'rejects a body that was changed after signing' do
      assert_not Buymeacoffee::VerifySignature.call(raw_body: "#{BODY} ", signature: sign(BODY, SECRET), secret: SECRET)
    end

    test 'rejects a missing signature or secret' do
      assert_not verify(nil)
      assert_not Buymeacoffee::VerifySignature.call(raw_body: BODY, signature: sign(BODY, SECRET), secret: nil)
    end

    private

    def sign(body, secret)
      OpenSSL::HMAC.hexdigest('SHA256', secret, body)
    end

    def verify(signature)
      Buymeacoffee::VerifySignature.call(raw_body: BODY, signature:, secret: SECRET)
    end
  end
end
