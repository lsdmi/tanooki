# frozen_string_literal: true

module Notifications
  # Navbar «Сповіщення» chrome: unread comments and unseen paragraph-error reports.
  module NavBadgeHelper
    BADGE_FRAME_IDS = %w[
      nav-avatar-dot
      nav-notification-badge
      mobile-nav-avatar-dot
      mobile-nav-notification-badge
    ].freeze

    def show_nav_notification_badge?
      show_comment_status? || nav_paragraph_reports_pending?
    end

    def notification_badge_frame_id
      requested = params[:frame].to_s
      return requested if BADGE_FRAME_IDS.include?(requested)

      params[:variant] == 'dot' ? 'nav-avatar-dot' : 'nav-notification-badge'
    end

    def nav_paragraph_reports_pending?
      return false unless current_user
      return false unless Studio::ParagraphReportsAccess.allowed?(current_user)

      latest_id = ParagraphReports::InboxCollector.new(current_user).latest_open_id
      return false unless latest_id

      current_user.latest_read_paragraph_report_id != latest_id
    end
  end
end
