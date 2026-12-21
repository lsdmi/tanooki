# frozen_string_literal: true

module SiteAnnouncements
  # Picks the single announcement to show on home for this viewer in the active date window.
  class Current
    def self.call(...) = new(...).call

    def initialize(user:)
      @user = user
    end

    def call
      SiteAnnouncement.scheduled.find { |row| visible_to_viewer?(row) }
    end

    private

    attr_reader :user

    def visible_to_viewer?(row)
      case row.audience
      when 'signed_in' then user.present?
      when 'trainers' then user.present? && user.user_pokemons.exists?
      else true # everyone and unknown
      end
    end
  end
end
