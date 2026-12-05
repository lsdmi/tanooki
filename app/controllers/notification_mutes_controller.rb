# frozen_string_literal: true

# Per-fiction opt-out from new-chapter notifications. Existing notifications stay unread; only the next fan-out skips
# the reader (Notifications::Subscribers). Used by the ⋮ menu of a /library card, the shelf menu of the fiction page
# and the muted list of the Studio profile card.
class NotificationMutesController < ApplicationController
  before_action :authenticate_user!

  def create
    fiction = Fiction.find(params.expect(:fiction_id))
    respond_with_toggle(fiction, mute_fiction(fiction), t('notifications.mute.muted', title: fiction.title.squish))
  end

  def destroy
    mute = current_user.notification_mutes.find(params.expect(:id))
    fiction = mute.fiction
    mute.destroy!
    respond_with_toggle(fiction, nil, t('notifications.mute.unmuted', title: fiction.title.squish))
  end

  private

  # Muting twice is not an error. Two requests racing past the uniqueness check meet at the unique index instead.
  def mute_fiction(fiction)
    current_user.notification_mutes.find_or_create_by!(fiction:)
  rescue ActiveRecord::RecordNotUnique
    current_user.notification_mutes.find_by!(fiction:)
  end

  def respond_with_toggle(fiction, mute, message)
    respond_to do |format|
      format.turbo_stream { render turbo_stream: toggle_streams(fiction, mute, message) }
      format.html { redirect_back_or_to library_path, status: :see_other, notice: message }
    end
  end

  def toggle_streams(fiction, mute, message)
    toggle = Library::FollowToggleComponent.new(fiction:, mute:)
    mark = Library::MutedMarkComponent.new(fiction:, muted: mute.present?)
    turbo_stream_notice(message) + [
      turbo_stream.replace(toggle.dom_id, html: render_to_string(toggle, layout: false)),
      turbo_stream.replace(mark.dom_id, html: render_to_string(mark, layout: false)),
      turbo_stream.remove(Notifications::SettingsCardComponent.muted_dom_id(fiction))
    ]
  end
end
