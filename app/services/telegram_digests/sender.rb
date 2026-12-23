# frozen_string_literal: true

require 'telegram/bot'

module TelegramDigests
  # Posts HTML digests to Telegram with a few retries on API errors.
  # Default channel is @bakaInUa; override with TELEGRAM_CHAT_ID (e.g. @bakaTgTest).
  class Sender
    DEFAULT_CHAT_ID = '@bakaInUa'
    ATTEMPTS = 5

    def self.call(text, chat_id: self.chat_id, disable_preview: false, reply_markup: nil)
      new(text, chat_id:, disable_preview:, reply_markup:).call
    end

    def self.chat_id
      ENV.fetch('TELEGRAM_CHAT_ID', DEFAULT_CHAT_ID)
    end

    def initialize(text, chat_id: self.class.chat_id, disable_preview: false, reply_markup: nil)
      @text = text
      @chat_id = chat_id
      @disable_preview = disable_preview
      @reply_markup = reply_markup
    end

    def call
      attempt = 0
      begin
        attempt += 1
        TelegramBot.client.api.send_message(**message_params)
      rescue Telegram::Bot::Exceptions::ResponseError => e
        raise if attempt >= ATTEMPTS || !retryable?(e)

        sleep(attempt)
        retry
      end
    end

    private

    # 400/403 will not change on the next attempt. 429 and Telegram outages might.
    def retryable?(error)
      code = error.error_code.to_i
      code == 429 || code >= 500
    end

    def message_params
      params = { chat_id: @chat_id, text: @text, parse_mode: 'HTML' }
      params[:reply_markup] = @reply_markup if @reply_markup
      return params unless @disable_preview

      # Must be a gem type: a plain Hash is sent as form fields that Telegram ignores.
      params.merge(link_preview_options: Telegram::Bot::Types::LinkPreviewOptions.new(is_disabled: true))
    end
  end
end
