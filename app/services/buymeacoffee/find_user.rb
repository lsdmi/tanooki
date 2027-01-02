# frozen_string_literal: true

module Buymeacoffee
  # Baka account for a BuyMeACoffee supporter email. A matching site email wins; otherwise the user from the
  # latest event already tied to that BMC email, so a manual bind keeps working on later renewals and refunds.
  class FindUser
    def self.call(email) = new(email).call

    def initialize(email)
      @email = email.to_s.strip.downcase.presence
    end

    def call
      return if email.blank?

      User.find_by(email:) || previously_bound_user
    end

    private

    attr_reader :email

    def previously_bound_user
      user_id = BuymeacoffeeEvent.where(supporter_email: email).where.not(user_id: nil).order(id: :desc).pick(:user_id)
      User.find_by(id: user_id) if user_id
    end
  end
end
