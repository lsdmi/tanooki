# frozen_string_literal: true

# A BuyMeACoffee webhook event we accepted. status says what it did:
# matched (credit granted to the user), unmatched (no Baka account and no earlier bind for that BMC email;
# an admin can bind it later), refunded, ignored (type we do not act on).
class BuymeacoffeeEvent < ApplicationRecord
  belongs_to :user, optional: true
  has_many :feature_requests, dependent: :nullify

  enum :status, { matched: 'matched', unmatched: 'unmatched', refunded: 'refunded', ignored: 'ignored' },
       validate: true

  validates :external_event_id, :event_type, presence: true
  validates :external_event_id, uniqueness: true
end
