# frozen_string_literal: true

module SiteCredits
  # Mutates +users.site_credits+ and appends a ledger row under +user.with_lock+.
  # Pass +already_locked: true+ when the caller already holds the user row lock.
  class Apply
    Result = Data.define(:ok, :entry, :balance, :error)

    INSUFFICIENT = 'Недостатньо кредитів Баки.'
    INVALID_REASON = 'Невідома причина зміни балансу.'

    def self.call(user:, delta:, reason:, **) = new(user:, delta:, reason:, **).call

    def initialize(user:, delta:, reason:, **opts)
      @user = user
      @delta = delta.to_i
      @reason = reason.to_s
      @reference = opts[:reference]
      @buymeacoffee_event = opts[:buymeacoffee_event]
      @already_locked = opts.fetch(:already_locked, false)
      @clamp_at_zero = opts.fetch(:clamp_at_zero, false)
    end

    def call
      return failure(INVALID_REASON) unless SiteCreditLedgerEntry::REASONS.include?(reason)
      return failure('Нульова зміна.') if delta.zero?

      already_locked ? apply! : user.with_lock { apply! }
    end

    private

    attr_reader :user, :delta, :reason, :reference, :buymeacoffee_event, :already_locked, :clamp_at_zero

    def apply!
      actual = actual_delta
      return failure(INSUFFICIENT) if actual.nil?
      return success_noop if actual.zero?

      persist!(actual)
    end

    def persist!(actual)
      user.update!(site_credits: user.site_credits + actual)
      entry = SiteCreditLedgerEntry.create!(
        user:, delta: actual, reason:, reference:, buymeacoffee_event:
      )
      Result.new(ok: true, entry:, balance: user.site_credits, error: nil)
    end

    # nil = spend blocked; 0 = clamp ate the whole delta (no ledger row).
    def actual_delta
      next_balance = user.site_credits + delta
      return delta if next_balance >= 0
      return nil unless clamp_at_zero

      -user.site_credits
    end

    def success_noop
      Result.new(ok: true, entry: nil, balance: user.site_credits, error: nil)
    end

    def failure(message)
      Result.new(ok: false, entry: nil, balance: user.site_credits, error: message)
    end
  end
end
