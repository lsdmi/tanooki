# frozen_string_literal: true

require 'test_helper'

class NotificationMuteTest < ActiveSupport::TestCase
  setup do
    @user = users(:user_two)
    @fiction = fictions(:one)
  end

  test 'is valid for a reader and a fiction' do
    assert_predicate NotificationMute.new(user: @user, fiction: @fiction), :valid?
  end

  test 'allows one mute per reader and fiction' do
    NotificationMute.create!(user: @user, fiction: @fiction)
    duplicate = NotificationMute.new(user: @user, fiction: @fiction)

    assert_not duplicate.valid?
    assert duplicate.errors.of_kind?(:fiction_id, :taken)
  end

  test 'the database rejects a duplicate mute' do
    NotificationMute.create!(user: @user, fiction: @fiction)

    assert_raises(ActiveRecord::RecordNotUnique) do
      NotificationMute.insert_all!([{ user_id: @user.id, fiction_id: @fiction.id, created_at: Time.current }])
    end
  end

  test 'a second reader can mute the same fiction' do
    NotificationMute.create!(user: @user, fiction: @fiction)

    assert_predicate NotificationMute.new(user: users(:user_one), fiction: @fiction), :valid?
  end
end
