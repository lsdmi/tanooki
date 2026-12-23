# frozen_string_literal: true

require 'telegram/bot'

# Channel bot that posts site digests and team chapter releases (TELEGRAM_KEY).
module TelegramDigests
  # Public handle teams add as a channel admin. Not the personal notification bot.
  BOT_USERNAME = 'BakaInUaBot'

  def self.bot_url
    "https://t.me/#{BOT_USERNAME}"
  end

  # The team handle is wrong, or @BakaInUaBot is not in the channel. A retry succeeds only after they fix that.
  def self.channel_unavailable?(error)
    return false unless error.is_a?(Telegram::Bot::Exceptions::ResponseError)

    code = error.error_code.to_i
    return true if code == 403

    description = error.data['description'] || error.data[:description]
    code == 400 && description.to_s.match?(/chat not found|peer_id_invalid/i)
  end
end
