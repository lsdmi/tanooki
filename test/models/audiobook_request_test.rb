# frozen_string_literal: true

require 'test_helper'

class AudiobookRequestTest < ActiveSupport::TestCase
  test 'one user keeps a single pending request per fiction' do
    request = AudiobookRequest.create!(user: users(:user_two), fiction: fictions(:one))
    duplicate = AudiobookRequest.new(user: request.user, fiction: request.fiction)

    assert_not duplicate.valid?
    assert_predicate duplicate.errors[:user_id], :present?
  end

  test 'a fulfilled request does not block a later request for the same fiction' do
    request = AudiobookRequest.create!(user: users(:user_two), fiction: fictions(:one), status: :fulfilled)
    later = AudiobookRequest.new(user: request.user, fiction: request.fiction)

    assert_predicate later, :valid?
  end
end
