# frozen_string_literal: true

module Notifications
  # «Сповіщення про нові розділи» card of the Studio profile tab: the account-wide switch (users.notifications_enabled)
  # and the fictions the reader muted, each with a way back. Replaced in place by NotificationSettingsController; a row
  # leaves the list through NotificationMutesController#destroy, which removes it by `muted_dom_id`.
  class SettingsCardComponent < ViewComponent::Base
    DOM_ID = 'notification-settings-card'

    def self.muted_dom_id(fiction)
      "notification-muted-#{fiction.id}"
    end

    def initialize(user:, telegram_deep_link: nil)
      super()
      @user = user
      @telegram_deep_link = telegram_deep_link
    end

    def dom_id
      DOM_ID
    end

    private

    attr_reader :user, :telegram_deep_link

    def enabled?
      user.notifications_enabled
    end

    def mutes
      @mutes ||= user.notification_mutes.includes(:fiction).order(id: :desc).to_a
    end

    def muted_dom_id(fiction)
      self.class.muted_dom_id(fiction)
    end

    def switch_label
      t(enabled? ? 'notifications.settings.turn_off' : 'notifications.settings.turn_on')
    end
  end
end
