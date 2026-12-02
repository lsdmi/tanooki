# frozen_string_literal: true

# Actions for the new-chapter markers on the /library cards.
# Every action reads through current_user, so another reader's rows are never reachable.
class NotificationsController < ApplicationController
  before_action :authenticate_user!

  # Fired by notification_read_controller.js as the reader opens a row; the browser is already on its way to the
  # chapter, so there is nothing to render.
  def read
    notification = current_user.notifications.find(params.expect(:id))
    Notifications::MarkRead.fiction(current_user, notification.fiction_id)
    head :no_content
  end

  def read_all
    Notifications::MarkRead.all(current_user)
    redirect_back_or_to library_path, status: :see_other, notice: t('notifications.inbox.all_read')
  end
end
