# frozen_string_literal: true

module Buymeacoffee
  # Applies one verified BuyMeACoffee event and returns its outcome:
  #   :matched / :unmatched / :refunded / :ignored — stored and applied,
  #   :duplicate — this event_id was already processed, nothing changed,
  #   :invalid — the envelope has no event_id, nothing stored.
  class ProcessEvent
    CURRENCY = 'CAD'
    DEFAULT_MIN_AMOUNT = 5

    def self.call(payload)
      new(payload).call
    end

    def initialize(payload)
      @payload = payload
      @type = payload['type'].to_s
      @data = payload['data'].is_a?(Hash) ? payload['data'] : {}
    end

    def call
      return :invalid if external_event_id.blank?
      return :duplicate if BuymeacoffeeEvent.exists?(external_event_id:)

      event = record_event
      return :duplicate if event.nil?

      dispatch(event)
    end

    private

    def dispatch(event)
      case @type
      when 'donation.created' then handle_donation(event)
      when 'donation.refunded' then handle_refund(event)
      when 'membership.started', 'membership.updated' then handle_membership(event, active: true)
      when 'membership.cancelled' then handle_membership(event, active: false)
      else
        event.update!(status: :ignored)
        :ignored
      end
    end

    def handle_donation(event)
      user = user_for(event.supporter_email)
      matched = user.present? && eligible_amount?(event)
      grant_credits(user, 1, event:) if matched
      event.update!(user:, status: matched ? :matched : :unmatched)
      event.status.to_sym
    end

    # Simplification: a refund takes one credit back even if that credit was already spent on an idea.
    def handle_refund(event)
      user = user_for(event.supporter_email)
      revoke_credit(user, event:) if user
      event.update!(user:, status: :refunded)
      :refunded
    end

    def handle_membership(event, active:)
      user = user_for(event.supporter_email)
      event.update!(user:, status: user ? :matched : :unmatched)
      return event.status.to_sym if user.nil?

      active ? apply_active_membership(user, event) : user.update!(buymeacoffee_tier: nil)
      event.status.to_sym
    end

    def apply_active_membership(user, event)
      tier = membership_tier
      user.update!(buymeacoffee_tier: tier) if tier
      credits = MembershipCredits.count_for(tier:, duration_type: @data['duration_type'])
      return if credits.zero?
      return if MembershipCredits.already_granted?(user:, period_start: @data['current_period_start'],
                                                   external_event_id:)

      grant_credits(user, credits, event:)
    end

    def record_event
      BuymeacoffeeEvent.create!(
        external_event_id:, event_type: @type, status: :ignored, payload: @payload, amount_cents:,
        supporter_email: @data['supporter_email'].to_s.strip.downcase.presence,
        currency: @data['currency'].to_s.upcase
      )
    rescue ActiveRecord::RecordNotUnique
      nil
    end

    def external_event_id = @payload['event_id'].to_s

    # Verified against donation.created test payload (2026-12-14): data.amount is a number, not cents.
    def amount_cents
      amount = BigDecimal(@data['amount'].to_s, exception: false) || 0
      (amount * 100).round.to_i
    end

    # Live currency is CAD. BMC test fixtures use USD + john@example.com — those stay unmatched.
    def eligible_amount?(event)
      currency = ENV.fetch('BUYMEACOFFEE_CURRENCY', CURRENCY).upcase
      min = ENV.fetch('BUYMEACOFFEE_FEATURE_REQUEST_MIN_CAD', DEFAULT_MIN_AMOUNT).to_i * 100
      event.currency == currency && event.amount_cents >= min
    end

    def user_for(email) = email.present? ? User.find_by(email:) : nil

    def membership_tier
      MembershipCredits.tier_for_name(@data['membership_level_name'])
    end

    def grant_credits(user, count, event:)
      SiteCredits::Apply.call(user:, delta: count, reason: 'bmc_grant', buymeacoffee_event: event)
    end

    def revoke_credit(user, event:)
      SiteCredits::Apply.call(
        user:,
        delta: -1,
        reason: 'bmc_refund',
        buymeacoffee_event: event,
        clamp_at_zero: true
      )
    end
  end
end
