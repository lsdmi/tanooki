# frozen_string_literal: true

require 'test_helper'

module Users
  class ContentFilterAiTest < ActionDispatch::IntegrationTest
    include Devise::Test::IntegrationHelpers

    test 'settings shows the AI translations toggle off by default' do
      sign_in users(:user_two)

      get studio_section_path(section: 'settings')

      assert_select 'input#content_filter_hide_ai[checked]', count: 0
      assert_select 'label[for=content_filter_hide_ai]', text: /Не показувати переклади з ШІ/
    end

    test 'an account saves hide AI translations' do
      user = users(:user_one)
      sign_in user

      patch content_filter_path,
            params: { max_content_rating: '16', hide_ai_translations: '1' },
            as: :turbo_stream

      assert_response :success
      assert user.reload.hide_ai_translations
    end

    test 'rating all keeps the saved hide AI flag' do
      user = users(:user_one)
      user.update!(hide_ai_translations: true)
      sign_in user

      patch content_filter_path,
            params: { max_content_rating: '', hide_ai_translations: '1' },
            as: :turbo_stream

      stored = [user.reload.hide_ai_translations, user.content_filter]

      assert_equal [true, nil], stored
      assert_select 'input#content_filter_hide_ai[checked]'
    end
  end
end
