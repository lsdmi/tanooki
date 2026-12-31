# frozen_string_literal: true

require 'test_helper'

module Studio
  class AiAssistsControllerTest < ActionDispatch::IntegrationTest
    include Devise::Test::IntegrationHelpers

    setup do
      @fiction = fictions(:one)
      @pair = FictionScanlator.create!(fiction: @fiction, scanlator: scanlators(:two))
    end

    test 'a team member updates their own pair and sees the new state' do
      sign_in users(:user_two)

      patch studio_ai_assist_path, params: {
        fiction_id: @fiction.id, scanlator_id: scanlators(:two).id, ai_assist: 'assisted'
      }

      assert_redirected_to studio_section_path(section: 'works')
      follow_redirect!

      assert_equal 'assisted', @pair.reload.ai_assist
      assert_select 'select[name=ai_assist] option[selected=selected]',
                    text: I18n.t('ai_translation_markers.states.assisted')
    end

    test 'a team member cannot update another team pair' do
      sign_in users(:user_two)

      patch studio_ai_assist_path, params: {
        fiction_id: @fiction.id, scanlator_id: scanlators(:one).id, ai_assist: 'none'
      }

      assert_redirected_to studio_section_path(section: 'works')
      assert_nil fiction_scanlators(:one).reload.ai_assist
    end

    test 'an admin updates any pair' do
      sign_in users(:user_one)

      patch studio_ai_assist_path, params: {
        fiction_id: @fiction.id, scanlator_id: scanlators(:two).id, ai_assist: 'none'
      }

      assert_equal 'none', @pair.reload.ai_assist
    end

    test 'a turbo save replaces only the fiction pair row' do
      sign_in users(:user_two)

      patch studio_ai_assist_path,
            params: { fiction_id: @fiction.id, scanlator_id: scanlators(:two).id, ai_assist: 'assisted' },
            as: :turbo_stream

      assert_equal 'assisted', @pair.reload.ai_assist
      assert_select 'turbo-stream[action=replace][target=?]', "ai_assist_fiction_#{@fiction.id}"
      assert_select 'p', text: I18n.t('ai_translation_markers.studio.saved_quiet')
    end

    test 'a turbo save shows the chosen state on the replaced row' do
      sign_in users(:user_two)

      patch studio_ai_assist_path,
            params: { fiction_id: @fiction.id, scanlator_id: scanlators(:two).id, ai_assist: 'assisted' },
            as: :turbo_stream

      assert_select 'summary', text: /#{Regexp.escape(I18n.t('ai_translation_markers.states.assisted'))}/
    end
  end
end
