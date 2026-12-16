# frozen_string_literal: true

module SiteAnnouncements
  # Picks the single announcement to show on home for this viewer (date window, not dismissed).
  class Current
    def self.call(...) = new(...).call

    def initialize(user:, dismissed_ids: [])
      @user = user
      @dismissed_ids = Array(dismissed_ids).map(&:to_i)
    end

    def call
      candidates = SiteAnnouncement.scheduled.to_a
      return nil if candidates.empty?

      hidden = dismissed_ids | user_dismissed_ids
      candidates.find { |row| hidden.exclude?(row.id) && visible_to_viewer?(row) }
    end

    private

    attr_reader :user, :dismissed_ids

    def user_dismissed_ids
      return [] if user.nil?

      SiteAnnouncementDismissal.where(user_id: user.id).pluck(:site_announcement_id)
    end

    def visible_to_viewer?(row)
      case row.audience
      when 'signed_in' then user.present?
      when 'trainers' then user.present? && user.user_pokemons.exists?
      else true # everyone and unknown
      end
    end
  end
end
