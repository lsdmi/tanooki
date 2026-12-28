# frozen_string_literal: true

require 'digest'

module Audiobooks
  # SHA-256 of the exact narration text that went to TTS.
  class ContentDigest
    def self.call(text)
      Digest::SHA256.hexdigest(text.to_s)
    end
  end
end
