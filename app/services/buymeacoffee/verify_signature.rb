# frozen_string_literal: true

module Buymeacoffee
  # True only when the x-signature-sha256 header is the HMAC-SHA256 of the raw request body under the signing secret.
  # Compared in constant time; the body must be the bytes BuyMeACoffee signed, so callers pass request.raw_post.
  class VerifySignature
    def self.call(raw_body:, signature:, secret:)
      return false if secret.blank? || signature.blank?

      expected = OpenSSL::HMAC.hexdigest('SHA256', secret, raw_body)
      ActiveSupport::SecurityUtils.secure_compare(expected, signature.to_s.strip)
    end
  end
end
