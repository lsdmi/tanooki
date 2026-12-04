# frozen_string_literal: true

# Connects and disconnects the reader's Telegram chat from the notification settings card. Connecting only issues the
# one-time link to the bot; the chat is linked when the bot receives /start (TelegramWebhooksController).
class TelegramLinksController < ApplicationController
  before_action :authenticate_user!
  before_action :require_bot

  def create
    return respond_with_card(t('notifications.settings.telegram.already_connected')) if connected?

    token = TelegramNotifications::Linking.issue(current_user)
    respond_with_card(t('notifications.settings.telegram.link_ready'),
                      deep_link: TelegramNotifications::Bot.deep_link(token))
  end

  def destroy
    link = TelegramLink.of(current_user)
    TelegramNotifications::Linking.revoke(link) if link
    respond_with_card(t('notifications.settings.telegram.disconnected'))
  end

  private

  def require_bot
    head :not_found unless TelegramNotifications::Bot.configured?
  end

  def connected?
    TelegramLink.of(current_user)&.active?
  end

  def respond_with_card(message, deep_link: nil)
    card = Notifications::SettingsCardComponent.new(user: current_user, telegram_deep_link: deep_link)
    render turbo_stream: turbo_stream_notice(message) +
                         [turbo_stream.replace(card.dom_id, html: render_to_string(card, layout: false))]
  end
end
