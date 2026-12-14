# frozen_string_literal: true

module Webhooks
  # BuyMeACoffee → site. No session and no CSRF token, so a call is trusted only when x-signature-sha256 matches the raw
  # body under BUYMEACOFFEE_WEBHOOK_SECRET. Unconfigured secret answers 404, like the Telegram webhook.
  class BuymeacoffeeController < ActionController::API
    SIGNATURE_HEADER = 'X-Signature-Sha256'

    def create
      secret = ENV.fetch('BUYMEACOFFEE_WEBHOOK_SECRET', nil)
      return head :not_found if secret.blank?

      raw = request.raw_post
      return head :unauthorized unless signature_valid?(raw, secret)

      payload = JSON.parse(raw)
      return head :bad_request unless payload.is_a?(Hash)

      outcome = Buymeacoffee::ProcessEvent.call(payload)
      head outcome == :invalid ? :bad_request : :ok
    rescue JSON::ParserError
      head :bad_request
    end

    private

    def signature_valid?(raw, secret)
      Buymeacoffee::VerifySignature.call(raw_body: raw, signature: request.headers[SIGNATURE_HEADER], secret:)
    end
  end
end
