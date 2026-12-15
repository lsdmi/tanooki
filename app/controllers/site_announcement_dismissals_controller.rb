# frozen_string_literal: true

# Closes the home broadcast strip for this viewer (DB for members, signed cookie for guests).
class SiteAnnouncementDismissalsController < ApplicationController
  def create
    announcement = SiteAnnouncement.find_by(id: params.expect(:site_announcement_id))
    return head :not_found if announcement.nil?

    remember(announcement)
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.remove(dom_id(announcement, :banner)) }
      format.html { redirect_back_or_to root_path, status: :see_other }
    end
  end

  private

  def remember(announcement)
    if user_signed_in?
      SiteAnnouncements::Dismiss.call(user: current_user, announcement:)
    else
      SiteAnnouncements::GuestCookie.add(cookies, announcement.id)
    end
  end

  def dom_id(record, prefix)
    ActionView::RecordIdentifier.dom_id(record, prefix)
  end
end
