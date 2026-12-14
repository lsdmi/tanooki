# frozen_string_literal: true

require 'test_helper'

class FeatureRequestTest < ActiveSupport::TestCase
  setup { @user = users(:user_two) }

  test 'a valid idea is submitted by default' do
    request = FeatureRequest.new(user: @user, title: 'Темна тема', description: 'Для нічного читання')

    assert_predicate request, :valid?
    assert_predicate request, :submitted?
  end

  test 'the title is capped at 120 characters' do
    request = FeatureRequest.new(user: @user, title: 'а' * 121, description: 'x')

    assert_not request.valid?
    assert request.errors.of_kind?(:title, :too_long)
  end

  test 'a declined idea needs the reason' do
    request = FeatureRequest.create!(user: @user, title: 'Ідея', description: 'Опис')
    request.status = :declined

    assert_not request.valid?
    assert request.errors.of_kind?(:admin_note, :blank)

    request.admin_note = 'Занадто великий обсяг для поточного етапу'

    assert_predicate request, :valid?
  end
end
