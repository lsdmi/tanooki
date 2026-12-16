# frozen_string_literal: true

module Buymeacoffee
  # Manually attaches an unmatched BuyMeACoffee event to a Baka user and grants
  # the same credits ProcessEvent would have granted had the email matched.
  class BindEvent
    Result = Data.define(:ok, :event, :error)
    NOT_UNMATCHED = 'Подія вже прив’язана або не потребує прив’язки.'
    NO_USER = 'Користувача не знайдено.'

    def self.call(...) = new(...).call

    def initialize(event:, user:)
      @event = event
      @user = user
    end

    def call
      return failure(NO_USER) if user.nil?

      bind_locked
    end

    private

    attr_reader :event, :user

    def bind_locked
      outcome = nil
      event.with_lock do
        outcome = failure(NOT_UNMATCHED) unless event.unmatched?
        next if outcome

        apply_side_effects
        event.update!(user:, status: :matched)
        outcome = Result.new(ok: true, event:, error: nil)
      end
      outcome
    end

    def apply_side_effects
      case event.event_type
      when 'donation.created' then grant_donation_credit
      when 'membership.started', 'membership.updated' then apply_active_membership
      when 'membership.cancelled' then user.update!(buymeacoffee_tier: nil)
      end
    end

    def grant_donation_credit
      grant_credits(1) if eligible_donation?
    end

    def apply_active_membership
      tier = MembershipCredits.tier_for_name(payload_data['membership_level_name'])
      user.update!(buymeacoffee_tier: tier) if tier
      grant_membership_credits(tier)
    end

    def grant_membership_credits(tier)
      credits = MembershipCredits.count_for(tier:, duration_type: payload_data['duration_type'])
      return if credits.zero?
      return if MembershipCredits.already_granted?(user:, period_start: payload_data['current_period_start'],
                                                   external_event_id: event.external_event_id)

      grant_credits(credits)
    end

    def eligible_donation?
      currency = ENV.fetch('BUYMEACOFFEE_CURRENCY', ProcessEvent::CURRENCY).upcase
      min = ENV.fetch('BUYMEACOFFEE_FEATURE_REQUEST_MIN_CAD', ProcessEvent::DEFAULT_MIN_AMOUNT).to_i * 100
      event.currency == currency && event.amount_cents >= min
    end

    def grant_credits(count)
      SiteCredits::Apply.call(
        user:,
        delta: count,
        reason: 'bmc_grant',
        buymeacoffee_event: event
      )
    end

    def payload_data
      payload = event.payload
      data = payload.is_a?(Hash) ? payload['data'] : nil
      data.is_a?(Hash) ? data : {}
    end

    def failure(message)
      Result.new(ok: false, event:, error: message)
    end
  end
end
