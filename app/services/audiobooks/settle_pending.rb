# frozen_string_literal: true

module Audiobooks
  # Refunds pending requests that can no longer be fulfilled.
  class SettlePending
    def self.call
      AudiobookRequest.pending.includes(:fiction).find_each do |request|
        RefundRequest.call(request:) if blocked_fiction?(request.fiction)
      end
    end

    def self.blocked_fiction?(fiction)
      fiction.blank? || fiction.deleted? || fiction.merged_into_id.present? || fiction.licensed?
    end
    private_class_method :blocked_fiction?
  end
end
