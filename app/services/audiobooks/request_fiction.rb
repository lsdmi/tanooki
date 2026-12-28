# frozen_string_literal: true

module Audiobooks
  # Spends one Baka credit on a voice-over request for one fiction. Access waits until the owner grants a snapshot.
  class RequestFiction
    Result = Data.define(:ok, :request, :error)

    def self.call(user:, fiction:)
      new(user:, fiction:).call
    end

    def initialize(user:, fiction:)
      @user = user
      @fiction = fiction
    end

    def call
      return failure(skip_message) if skip_fiction?

      @user.with_lock { request_under_lock }
    rescue ActiveRecord::RecordInvalid => e
      failure(e.record.errors.full_messages.to_sentence)
    end

    private

    def request_under_lock
      existing = AudiobookRequest.pending.find_by(user: @user, fiction: @fiction)
      return success(existing) if existing
      return failure('Немає кредитів Баки.') if @user.site_credits < 1

      request = AudiobookRequest.create!(user: @user, fiction: @fiction, status: :pending)
      spend_or_rollback!(request)
    end

    def skip_fiction?
      @fiction.blank? || @fiction.deleted? || @fiction.merged_into_id.present? || @fiction.licensed?
    end

    def skip_message
      return 'Ліцензований твір без аудіо.' if @fiction&.licensed?

      'Твір недоступний.'
    end

    def spend_or_rollback!(request)
      spent = SiteCredits::Apply.call(
        user: @user, delta: -1, reason: 'spend_audiobook_request',
        reference: request, already_locked: true
      )
      return success(request) if spent.ok

      request.destroy!
      failure('Немає кредитів Баки.')
    end

    def success(request)
      Result.new(ok: true, request:, error: nil)
    end

    def failure(message)
      Result.new(ok: false, request: nil, error: message)
    end
  end
end
