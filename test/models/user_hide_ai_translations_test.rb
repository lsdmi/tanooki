# frozen_string_literal: true

require 'test_helper'

class UserHideAiTranslationsTest < ActiveSupport::TestCase
  test 'new accounts do not hide AI translations' do
    assert_not users(:user_two).hide_ai_translations
  end
end
