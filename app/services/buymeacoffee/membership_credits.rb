# frozen_string_literal: true

module Buymeacoffee
  # Credits for an active membership period. Verified against membership.started test payload (2026-12-14):
  # duration_type month|year, current_period_start, membership_level_id.
  module MembershipCredits
    # Must match BuyMeACoffee → Memberships → level names exactly (data.membership_level_name).
    TIER_BY_NAME = {
      'Прихильник' => 'supporter',
      'Меценат' => 'patron'
    }.freeze
    CREDITS_PER_MONTH = { 'supporter' => 1, 'patron' => 2 }.freeze

    module_function

    def tier_for_name(name)
      TIER_BY_NAME[name.to_s.strip]
    end

    def count_for(tier:, duration_type:)
      per_month = CREDITS_PER_MONTH[tier]
      return 0 if per_month.nil?

      duration_type.to_s == 'year' ? per_month * 12 : per_month
    end

    def already_granted?(user:, period_start:, external_event_id:)
      return false if period_start.blank?

      BuymeacoffeeEvent.where(user_id: user.id, status: :matched)
                       .where(event_type: %w[membership.started membership.updated])
                       .where.not(external_event_id:)
                       .find_each.any? { |e| e.payload.dig('data', 'current_period_start').to_s == period_start.to_s }
    end
  end
end
