# frozen_string_literal: true

module FeatureRequests
  # Spends one feature_request_credit and opens a FeatureRequest in one locked transaction.
  class Create
    Result = Data.define(:ok, :feature_request, :error)
    NO_CREDIT = 'Немає доступних пропозицій. Підтримайте Баку на BuyMeACoffee.'

    def self.call(...) = new(...).call

    def initialize(user:, title:, description:)
      @user = user
      @title = title
      @description = description
    end

    def call
      request = spend_and_build
      return failure(NO_CREDIT) if request == :no_credit
      return failure(request) if request.is_a?(String)

      Result.new(ok: true, feature_request: request, error: nil)
    rescue ActiveRecord::RecordInvalid => e
      failure(e.record.errors.full_messages.to_sentence)
    end

    private

    attr_reader :user, :title, :description

    def spend_and_build
      user.with_lock do
        return :no_credit if user.feature_request_credits < 1

        request = build_request
        return request.errors.full_messages.to_sentence unless request.valid?

        user.update!(feature_request_credits: user.feature_request_credits - 1)
        request.tap(&:save!)
      end
    end

    def build_request
      user.feature_requests.build(title:, description:, status: :submitted)
    end

    def failure(message)
      Result.new(ok: false, feature_request: nil, error: message)
    end
  end
end
