# frozen_string_literal: true

require 'test_helper'

# The «Не слідкувати» item in the shelf menu of the fiction page hero.
class FictionsFollowToggleTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @reader = users(:user_one)
    @fiction = fictions(:one)
    @target = "#library-follow-#{@fiction.id}"
    Rails.cache.delete("fiction_#{@fiction.id}")
    sign_in @reader
  end

  test 'a fiction on the shelf can be unfollowed from the hero menu' do
    get fiction_path(@fiction)

    assert_select "#{@target} form[action='#{notification_mutes_path}']"
    assert_select "#{@target} button", text: 'Не слідкувати за цим твором'
  end

  test 'a muted fiction offers to follow again' do
    NotificationMute.create!(user: @reader, fiction: @fiction)

    get fiction_path(@fiction)

    assert_select "#{@target} button", text: 'Слідкувати знову'
  end

  test 'a fiction off the shelf has no follow item' do
    ReadingProgress.where(user: @reader, fiction: @fiction).destroy_all

    get fiction_path(@fiction)

    assert_select @target, count: 0
  end

  test 'guests get no follow item' do
    sign_out @reader

    get fiction_path(@fiction)

    assert_select @target, count: 0
  end
end
