# frozen_string_literal: true

require 'test_helper'

class StudioAiAssistWorksTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @fiction = fictions(:one)
    FictionScanlator.create!(fiction: @fiction, scanlator: scanlators(:two))
  end

  test 'works list shows the team pair and the threshold hint' do
    sign_in users(:user_two)

    get studio_section_path(section: 'works')

    assert_select 'p', text: I18n.t('ai_translation_markers.studio.hint')
    assert_select 'select[name=ai_assist]'
    assert_select '[data-controller=anchored-menu] [role=listbox]'
  end

  test 'an unspecified pair with published chapters shows a reminder' do
    ChapterScanlator.create!(chapter: chapters(:one), scanlator: scanlators(:two))
    sign_in users(:user_two)

    get studio_section_path(section: 'works')

    assert_select 'p', text: I18n.t('ai_translation_markers.studio.reminder'), count: 1
    assert_select 'article p', text: I18n.t('ai_translation_markers.studio.reminder'), count: 0
  end

  test 'an answered pair shows the chosen state as text' do
    FictionScanlator.find_by!(fiction: @fiction, scanlator: scanlators(:two)).update!(ai_assist: 'none')
    sign_in users(:user_two)

    get studio_section_path(section: 'works')

    assert_select 'summary', text: /#{Regexp.escape(I18n.t('ai_translation_markers.states.none'))}/
  end

  test 'an admin sees a collapsed summary when a fiction has several teams' do
    sign_in users(:user_one)

    get studio_section_path(section: 'works')

    assert_select 'details summary', text: /#{Regexp.escape(I18n.t('ai_translation_markers.studio.field'))}/
    assert_select 'details summary', text: /не вказано/
  end

  test 'an admin sees each team declaration on the works list' do
    FictionScanlator.find_by!(fiction: @fiction, scanlator: scanlators(:one)).update!(ai_assist: 'assisted')
    FictionScanlator.find_by!(fiction: @fiction, scanlator: scanlators(:two)).update!(ai_assist: 'none')
    sign_in users(:user_one)

    get studio_section_path(section: 'works')

    assert_select 'summary', text: /#{Regexp.escape(I18n.t('ai_translation_markers.states.assisted'))}/
    assert_select 'summary', text: /#{Regexp.escape(I18n.t('ai_translation_markers.states.none'))}/
  end

  test 'fiction edit page does not set one mark for the whole work' do
    sign_in users(:user_one)

    get edit_fiction_path(@fiction)

    assert_response :success
    assert_select '[name=ai_assist]', count: 0
  end
end
