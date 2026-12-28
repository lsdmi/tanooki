# frozen_string_literal: true

module Audiobooks
  # Returns the spent credit when a pending request cannot be fulfilled.
  class RefundRequest
    Result = Data.define(:ok, :error)

    def self.call(...) = new(...).call

    def initialize(request:)
      @request = request
    end

    def call
      return failure('Заявку вже закрито.') unless @request.pending?

      @request.user.with_lock { refund_under_lock }
    end

    private

    def refund_under_lock
      @request.reload
      return failure('Заявку вже закрито.') unless @request.pending?

      spent = SiteCredits::Apply.call(
        user: @request.user, delta: 1, reason: 'refund_audiobook_request',
        reference: @request, already_locked: true
      )
      return failure(spent.error) unless spent.ok

      @request.destroy!
      Result.new(ok: true, error: nil)
    end

    def failure(message)
      Result.new(ok: false, error: message)
    end
  end
end
