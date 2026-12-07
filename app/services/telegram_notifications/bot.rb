# frozen_string_literal: true

require 'telegram/bot'

module TelegramNotifications
  # The personal notification bot, separate from the channel bot of TelegramDigests (TELEGRAM_KEY). Its secrets come
  # from credentials (`telegram_notifications: { token:, webhook_secret: }`); the TELEGRAM_NOTIFY_* variables stand in
  # for them where credentials are not at hand. Without both the feature stays off: no settings block, no webhook,
  # no digest. The username is public (it is in every t.me link), so it lives here, not among the secrets; credentials
  # or TELEGRAM_NOTIFY_BOT_USERNAME override it, e.g. to point a staging copy at another bot.
  class Bot
    USERNAME = 'bakachytalnia_bot'

    class << self
      def configured?
        token.present? && webhook_secret.present?
      end

      def token
        setting(:token, 'TELEGRAM_NOTIFY_BOT_TOKEN')
      end

      def username
        setting(:username, 'TELEGRAM_NOTIFY_BOT_USERNAME') || USERNAME
      end

      # Telegram sends it back in X-Telegram-Bot-Api-Secret-Token on every webhook call; it is how the call is verified.
      def webhook_secret
        setting(:webhook_secret, 'TELEGRAM_NOTIFY_WEBHOOK_SECRET')
      end

      def client
        Telegram::Bot::Client.new(token)
      end

      def deep_link(link_token)
        "https://t.me/#{username}?start=#{link_token}"
      end

      # One HTML message. A 429 waits what Telegram asks and tries once more; any other error is the caller's.
      def deliver(chat_id, text, reply_markup: nil)
        attempts = 0
        begin
          attempts += 1
          client.api.send_message(**message_params(chat_id, text, reply_markup))
        rescue Telegram::Bot::Exceptions::ResponseError => e
          raise unless e.error_code == 429 && attempts < 2

          sleep(retry_after(e))
          retry
        end
      end

      private

      def setting(key, env_name)
        Rails.application.credentials.dig(:telegram_notifications, key).presence || ENV[env_name].presence
      end

      def message_params(chat_id, text, reply_markup)
        params = { chat_id:, text:, parse_mode: 'HTML', link_preview_options: no_link_preview }
        reply_markup ? params.merge(reply_markup:) : params
      end

      # Must be a gem type: the client JSON-encodes only its own types and arrays, and a plain Hash goes out as
      # form fields (`link_preview_options[is_disabled]=true`) that Telegram ignores, so the preview stays on.
      def no_link_preview
        Telegram::Bot::Types::LinkPreviewOptions.new(is_disabled: true)
      end

      def retry_after(error)
        error.data.dig('parameters', 'retry_after').to_i.clamp(1, 30)
      end
    end
  end
end
