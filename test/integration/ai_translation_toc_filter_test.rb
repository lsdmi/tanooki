# frozen_string_literal: true

require 'test_helper'

class AiTranslationTocFilterTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @fiction = fictions(:one)
    @reader = users(:user_two)
    @reader.update!(hide_ai_translations: true)
    @other = scanlators(:two)
    FictionScanlator.create!(fiction: @fiction, scanlator: @other)
    fiction_scanlators(:one).update!(ai_assist: 'assisted')
    @theirs = Chapter.create!(
      fiction: @fiction, user: users(:user_two), title: 'Other', number: 3, content: 'x' * 500,
      scanlator_ids: [@other.id]
    )
    ChapterScanlator.create!(chapter: @theirs, scanlator: @other)
    sign_in @reader
  end

  test 'the fiction page hides AI-team chapters and keeps the other team' do
    get fiction_path(@fiction)

    assert_select "#chapter_list_chapter_#{chapters(:one).id}", count: 0
    assert_select "#chapter_list_chapter_#{@theirs.id}"
  end

  test 'opening the AI team shows an explanation and a settings link' do
    post chapter_team_fiction_path(@fiction, team: scanlators(:one).id), as: :turbo_stream
    get fiction_path(@fiction)

    assert_includes response.body, I18n.t('ai_translation_markers.public.toc_hidden')
    assert_select 'a[href=?][data-turbo-frame=_top]', studio_section_path(section: 'settings', anchor: 'content')
  end

  test 'jumping to a hidden AI chapter says the filter hid it' do
    get chapter_jump_fiction_url(@fiction, order: :desc, number: chapters(:one).number)

    assert_equal I18n.t('fictions.chapters_tab.jump.filtered', number: '1'), response.parsed_body['error']
  end

  test 'a direct AI chapter URL still opens with the mark' do
    get chapter_path(chapters(:one))

    assert_response :success
    assert_select '[aria-label=?]', I18n.t('ai_translation_markers.states.assisted')
  end

  test 'the flag off leaves AI-team chapters in the list' do
    @reader.update!(hide_ai_translations: false)

    get fiction_path(@fiction)

    assert_select "#chapter_list_chapter_#{chapters(:one).id}"
  end
end
