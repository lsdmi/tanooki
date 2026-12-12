# frozen_string_literal: true

module TelegramNotifications
  # One update from the Telegram webhook: /start <token> links the chat, /stop unlinks it, and a block of the bot
  # (my_chat_member → kicked) unlinks it too. Anything else is ignored. Only private chats are served.
  class Commands
    START = %r{\A/start(?:@\w+)?(?:\s+(?<token>\S+))?\z}
    STOP = %r{\A/stop(?:@\w+)?\z}

    def self.call(update)
      new(update).call
    end

    def initialize(update)
      @update = update
    end

    def call
      membership_change if @update['my_chat_member']
      message = @update['message']
      return unless message && message.dig('chat', 'type') == 'private'

      handle(message.dig('chat', 'id'), message['text'].to_s.strip)
    end

    private

    def handle(chat_id, text)
      if (match = START.match(text))
        start(chat_id, match[:token])
      elsif STOP.match?(text)
        stop(chat_id)
      end
    end

    def start(chat_id, token)
      return reply(chat_id, :start_help, url: profile_url) if token.blank?

      result = Linking.confirm(token:, chat_id:)
      reply(chat_id, { linked: :linked, invalid: :invalid, chat_taken: :chat_taken }.fetch(result.status))
    end

    def stop(chat_id)
      reply(chat_id, Linking.revoke_chat(chat_id) ? :stopped : :not_linked, url: profile_url)
    end

    def membership_change
      change = @update['my_chat_member']
      return unless change.dig('chat', 'type') == 'private' && change.dig('new_chat_member', 'status') == 'kicked'

      Linking.revoke_chat(change.dig('chat', 'id'))
    end

    # The notifications block of the profile, where the connect button is; the anchor is that tab's id.
    def profile_url
      Rails.application.routes.url_helpers.studio_section_url(section: 'settings', anchor: 'notifications',
                                                              host: ApplicationHelper::PRODUCTION_URL)
    end

    # A reply that fails (the reader blocked the bot meanwhile) must not turn the webhook into an error.
    def reply(chat_id, key, **vars)
      Bot.deliver(chat_id, I18n.t("telegram_notifications.replies.#{key}", **vars))
    rescue Telegram::Bot::Exceptions::ResponseError => e
      Rails.logger.warn("[TelegramNotifications::Commands] reply failed chat=#{chat_id} code=#{e.error_code}")
    end
  end
end
