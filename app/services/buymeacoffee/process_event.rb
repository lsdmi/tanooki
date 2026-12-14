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
      grant_credits(user, 1) if matched
      event.update!(user:, status: matched ? :matched : :unmatched)
      event.status.to_sym
    end

    # Simplification: a refund takes one credit back even if that credit was already spent on an idea.
    def handle_refund(event)
      user = user_for(event.supporter_email)
      revoke_credit(user) if user
      event.update!(user:, status: :refunded)
      :refunded
    end

    def handle_membership(event, active:)
      user = user_for(event.supporter_email)
      event.update!(user:, status: user ? :matched : :unmatched)
      return event.status.to_sym if user.nil?

      if active
        tier = tier_for(membership_level_id)
        user.update!(buymeacoffee_tier: tier) if tier
      else
        user.update!(buymeacoffee_tier: nil)
      end
      event.status.to_sym
    end

    def record_event
      BuymeacoffeeEvent.create!(event_attributes)
    rescue ActiveRecord::RecordNotUnique
      nil
    end

    def event_attributes
      { external_event_id:, event_type: @type, supporter_email: @data['supporter_email'].to_s.strip.downcase.presence,
        amount_cents:, currency: @data['currency'].to_s.upcase, status: :ignored, payload: @payload }
    end

    def external_event_id
      @payload['event_id'].to_s
    end

    # The amount field is unverified against real BuyMeACoffee payloads; confirm with a test event before launch.
    def amount_cents
      amount = BigDecimal(@data['amount'].to_s, exception: false) || 0
      (amount * 100).round.to_i
    end

    def eligible_amount?(event)
      event.currency == CURRENCY && event.amount_cents >= min_amount_cents
    end

    def min_amount_cents
      ENV.fetch('BUYMEACOFFEE_FEATURE_REQUEST_MIN_CAD', DEFAULT_MIN_AMOUNT).to_i * 100
    end

    # Matching is by email; MySQL's case-insensitive collation on users.email makes this case-insensitive.
    def user_for(email)
      return nil if email.blank?

      User.find_by(email:)
    end

    def membership_level_id
      @data['membership_level_id'].to_s
    end

    def tier_for(level_id)
      return nil if level_id.blank?
      return 'patron' if level_id == ENV['BUYMEACOFFEE_TIER_PATRON_ID']
      return 'supporter' if level_id == ENV['BUYMEACOFFEE_TIER_SUPPORTER_ID']

      nil
    end

    def grant_credits(user, count)
      user.with_lock { user.update!(feature_request_credits: user.feature_request_credits + count) }
    end

    def revoke_credit(user)
      user.with_lock { user.update!(feature_request_credits: [user.feature_request_credits - 1, 0].max) }
    end
  end
end
