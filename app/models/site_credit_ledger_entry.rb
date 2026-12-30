# frozen_string_literal: true

# One balance change for users.site_credits. Append-only; sum(delta) should match balance
# for entries created after the ledger existed (legacy balances have no historical rows).
class SiteCreditLedgerEntry < ApplicationRecord
  REASONS = %w[
    bmc_grant
    bmc_refund
    spend_feature_request
    refund_feature_request_decline
    spend_audiobook_request
    spend_audiobook_fiction
    refund_audiobook_request
    spend_shop_item
    spend_ads_free
    admin_adjust
  ].freeze

  belongs_to :user
  belongs_to :buymeacoffee_event, optional: true
  belongs_to :reference, polymorphic: true, optional: true

  validates :delta, presence: true, numericality: { only_integer: true, other_than: 0 }
  validates :reason, presence: true, inclusion: { in: REASONS }
end
