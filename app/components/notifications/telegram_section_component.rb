# frozen_string_literal: true

module Notifications
  # «Telegram» block of the notification settings card: connect (a one-time link to the personal bot), see that the
  # chat is connected, disconnect. Absent while the bot is not configured. The deep link exists only in the response
  # that issued it: the site keeps just its digest.
  class TelegramSectionComponent < ViewComponent::Base
    def initialize(user:, deep_link: nil)
      super()
      @user = user
      @deep_link = deep_link
    end

    def render?
      TelegramNotifications::Bot.configured?
    end

    private

    attr_reader :user, :deep_link

    def connected?
      TelegramLink.of(user)&.active?
    end

    def paused?
      !user.notifications_enabled
    end
  end
end
