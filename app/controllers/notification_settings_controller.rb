# frozen_string_literal: true

# The account-wide switch for new-chapter notifications (users.notifications_enabled). Fan-out skips a reader who
# turned it off; existing notifications and per-fiction mutes are left as they are.
class NotificationSettingsController < ApplicationController
  before_action :authenticate_user!

  def update
    enabled = ActiveModel::Type::Boolean.new.cast(params.expect(:notifications_enabled))
    return render turbo_stream: turbo_stream_alert(save_error), status: :unprocessable_content unless save(enabled)

    render turbo_stream: turbo_stream_notice(saved_message(enabled)) + [replace_card]
  end

  private

  def save(enabled)
    current_user.update(notifications_enabled: enabled)
  end

  def saved_message(enabled)
    t(enabled ? 'notifications.settings.saved_on' : 'notifications.settings.saved_off')
  end

  def save_error
    current_user.errors.full_messages.to_sentence.presence || t('notifications.settings.save_failed')
  end

  def replace_card
    card = Notifications::SettingsCardComponent.new(user: current_user)
    turbo_stream.replace(card.dom_id, html: render_to_string(card, layout: false))
  end
end
