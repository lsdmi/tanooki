# frozen_string_literal: true

module FeatureRequests
  # Admin status change for a FeatureRequest. Entering declined refunds one credit once
  # (re-saving an already-declined idea does not refund again).
  class UpdateStatus
    Result = Data.define(:ok, :feature_request, :error)
    ALLOWED = %w[accepted in_progress done declined].freeze
    INVALID_STATUS = 'Невірний статус.'

    def self.call(...) = new(...).call

    def initialize(feature_request:, status:, admin_note: nil)
      @feature_request = feature_request
      @status = status.to_s
      @admin_note = admin_note
    end

    def call
      return failure(INVALID_STATUS) unless ALLOWED.include?(status)

      apply
    rescue ActiveRecord::RecordInvalid => e
      failure(e.record.errors.full_messages.to_sentence)
    end

    private

    attr_reader :feature_request, :status, :admin_note

    def apply
      feature_request.user.with_lock { persist_under_lock }
      Result.new(ok: true, feature_request:, error: nil)
    end

    def persist_under_lock
      feature_request.reload
      already_declined = feature_request.declined?
      feature_request.assign_attributes(attrs)
      feature_request.save!
      refund_credit if !already_declined && feature_request.declined?
    end

    def attrs
      {
        status:,
        admin_note: admin_note.presence || feature_request.admin_note,
        decided_at: feature_request.decided_at || Time.current
      }
    end

    def refund_credit
      SiteCredits::Apply.call(
        user: feature_request.user,
        delta: 1,
        reason: 'refund_feature_request_decline',
        reference: feature_request,
        already_locked: true
      )
    end

    def failure(message)
      Result.new(ok: false, feature_request:, error: message)
    end
  end
end
