# frozen_string_literal: true

require 'test_helper'

module Contests
  class CreateAuthorPageTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_one_one_zero)
      @user.scanlator_users.delete_all
    end

    test 'returns the existing team when the user already has one' do
      existing = CreateAuthorPage.call(@user)

      assert_equal existing, CreateAuthorPage.call(@user)
    end

    test 'does not create a second card when the user name is already a live team title' do
      Scanlator.new(title: @user.name, slug: 'taken-author-name').save!(validate: false)

      error = assert_raises(CreateAuthorPage::TitleTaken) { CreateAuthorPage.call(@user) }

      assert_equal I18n.t('contests.author_page.title_taken'), error.message
      assert_empty @user.reload.scanlators
    end
  end
end
