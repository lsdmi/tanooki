# frozen_string_literal: true

# Channel bot that posts site digests and team chapter releases (TELEGRAM_KEY).
module TelegramDigests
  # Public handle teams add as a channel admin. Not the personal notification bot.
  BOT_USERNAME = 'BakaInUaBot'

  def self.bot_url
    "https://t.me/#{BOT_USERNAME}"
  end
end
