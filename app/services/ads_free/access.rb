# frozen_string_literal: true

module AdsFree
  # Ads stay hidden while a BuyMeACoffee membership is active or a prepaid pass is still running.
  class Access
    TIERS = %w[supporter patron].freeze

    def self.active?(user)
      membership?(user) || pass_active?(user)
    end

    def self.membership?(user)
      user.present? && TIERS.include?(user.buymeacoffee_tier)
    end

    def self.pass_active?(user)
      return false if user.blank?

      until_at = user.ads_free_until
      until_at.present? && until_at > Time.current
    end
  end
end
