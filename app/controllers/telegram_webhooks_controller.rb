# frozen_string_literal: true

# Telegram → site: updates of the personal notification bot (TelegramNotifications::Bot). No session and no CSRF, so
# the call is trusted only when it carries the secret token registered with setWebhook (rake telegram:set_webhook).
class TelegramWebhooksController < ActionController::API
  SECRET_HEADER = 'X-Telegram-Bot-Api-Secret-Token'

  def create
    return head :not_found unless TelegramNotifications::Bot.configured?
    return head :unauthorized unless authentic?

    TelegramNotifications::Commands.call(request.request_parameters)
    head :ok
  end

  private

  def authentic?
    ActiveSupport::SecurityUtils.secure_compare(request.headers[SECRET_HEADER].to_s,
                                                TelegramNotifications::Bot.webhook_secret)
  end
end
