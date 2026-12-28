# frozen_string_literal: true

require 'json'
require 'net/http'

module Audiobooks
  # Local ElevenLabs TTS. The site never calls this; only the owner runs it from a folder.
  class ElevenLabsTts
    class Error < StandardError; end

    VOICE_ID = 'ndzBDh5VK0dFeOP73Guh'
    MODEL_ID = 'eleven_v4'
    PROVIDER = 'elevenlabs'
    MAX_CHARS = 100_000
    ENDPOINT = "https://api.elevenlabs.io/v1/text-to-speech/#{VOICE_ID}?output_format=mp3_44100_128".freeze
    OPEN_TIMEOUT = 15
    READ_TIMEOUT = 1_200

    def self.call(text, previous_text: nil, next_text: nil)
      new.call(text, previous_text:, next_text:)
    end

    def self.api_key
      ENV['AUDIOBOOKS_TTS_API_KEY'].to_s.strip
    end

    def self.local_generate?
      Rails.env.development?
    end

    def call(text, previous_text: nil, next_text: nil)
      refuse_call!(text)

      response = post(payload(text, previous_text:, next_text:))
      return response.body if response.is_a?(Net::HTTPSuccess)

      raise Error, "ElevenLabs HTTP #{response.code}: #{error_detail(response)}"
    end

    private

    def refuse_call!(text)
      raise Error, 'TTS runs only from the local generate command' unless self.class.local_generate?
      raise Error, 'AUDIOBOOKS_TTS_API_KEY is missing' if self.class.api_key.blank?
      raise Error, 'narration text is blank' if text.to_s.strip.blank?
    end

    def payload(text, previous_text:, next_text:)
      body = { text: text.to_s, model_id: MODEL_ID }
      body[:previous_text] = previous_text if previous_text.present?
      body[:next_text] = next_text if next_text.present?
      body
    end

    def post(body)
      uri = URI(ENDPOINT)
      Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: OPEN_TIMEOUT,
                                          read_timeout: READ_TIMEOUT) do |http|
        http.request(build_request(uri, body))
      end
    rescue Timeout::Error, Errno::ETIMEDOUT => e
      raise Error, "ElevenLabs timed out: #{e.class}"
    end

    def build_request(uri, body)
      request = Net::HTTP::Post.new(uri)
      request['xi-api-key'] = self.class.api_key
      request['Accept'] = 'audio/mpeg'
      request['Content-Type'] = 'application/json'
      request.body = JSON.generate(body)
      request
    end

    def error_detail(response)
      parsed = JSON.parse(response.body)
      detail = parsed['detail']
      detail.is_a?(Hash) ? detail['message'].presence || detail.to_s : detail.to_s
    rescue JSON::ParserError
      response.body.to_s.truncate(200)
    end
  end
end
