# frozen_string_literal: true

module TelegramNotifications
  # Sends one link its digest and moves the link past it. The link advances only after Telegram accepted the message,
  # so a failed send is simply part of tomorrow's digest. A 403 means the reader blocked the bot: the link is revoked.
  class Deliver
    def self.call(link)
      new(link).call
    end

    def initialize(link)
      @link = link
    end

    # :sent, :empty or :revoked. Any other Telegram error propagates.
    def call
      builder = MessageBuilder.new(@link)
      return :empty if builder.empty?

      last_id = builder.last_notification_id
      Bot.deliver(@link.chat_id, builder.text, reply_markup: builder.reply_markup)
      @link.update!(last_notification_id: last_id)
      :sent
    rescue Telegram::Bot::Exceptions::ResponseError => e
      raise unless e.error_code == 403

      Linking.revoke(@link)
      :revoked
    end
  end
end
