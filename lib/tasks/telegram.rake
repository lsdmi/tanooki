# frozen_string_literal: true

namespace :telegram do
  desc 'Post a weekly Telegram digest (DIGEST=...; optional TELEGRAM_CHAT_ID=@bakaTgTest)'
  task digest: :environment do
    digest = ENV.fetch('DIGEST')
    TelegramDigests::Post.call(digest)
    puts "digest=#{digest} chat=#{TelegramDigests::Sender.chat_id} posted"
  rescue ArgumentError => e
    abort e.message
  end
end

namespace :telegram do
  desc 'Register the webhook of the personal notification bot (optional WEBHOOK_URL=https://...)'
  task set_webhook: :environment do
    unless TelegramNotifications::Bot.configured?
      abort 'Notification bot is not configured (credentials telegram_notifications or TELEGRAM_NOTIFY_*)'
    end

    url = ENV.fetch('WEBHOOK_URL') do
      Rails.application.routes.url_helpers.telegram_webhook_url(host: ApplicationHelper::PRODUCTION_URL)
    end
    TelegramNotifications::Bot.client.api.set_webhook(
      url:, secret_token: TelegramNotifications::Bot.webhook_secret, allowed_updates: %w[message my_chat_member]
    )
    puts "webhook=#{url}"
  end
end
