# frozen_string_literal: true

module SiteAnnouncements
  # Remembers that this signed-in user closed an announcement. Guests are handled via cookie in the controller.
  class Dismiss
    Result = Data.define(:ok, :error)
    MISSING = 'Новину не знайдено.'

    def self.call(...) = new(...).call

    def initialize(user:, announcement:)
      @user = user
      @announcement = announcement
    end

    def call
      return Result.new(ok: false, error: MISSING) if user.nil? || announcement.nil?

      SiteAnnouncementDismissal.find_or_create_by!(user:, site_announcement: announcement)
      Result.new(ok: true, error: nil)
    end

    private

    attr_reader :user, :announcement
  end
end
