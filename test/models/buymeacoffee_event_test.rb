# frozen_string_literal: true

require 'test_helper'

class BuymeacoffeeEventTest < ActiveSupport::TestCase
  test 'the external event id is unique' do
    BuymeacoffeeEvent.create!(external_event_id: 'dup-1', event_type: 'donation.created')
    twin = BuymeacoffeeEvent.new(external_event_id: 'dup-1', event_type: 'donation.created')

    assert_not twin.valid?
  end

  test 'status is one of the known values' do
    event = BuymeacoffeeEvent.new(external_event_id: 'st-1', event_type: 'donation.created', status: 'paid')

    assert_not event.valid?
    assert event.errors.of_kind?(:status, :inclusion)
  end
end
