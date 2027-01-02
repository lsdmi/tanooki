# frozen_string_literal: true

require 'test_helper'

class AiTranslationPublicMarkTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  MARK = I18n.t('ai_translation_markers.states.assisted')
  GUEST_HINT = 'сховати переклади з ШІ зі списків'

  setup do
    @fiction = fictions(:one)
    @pair = fiction_scanlators(:one)
    @chapter = chapters(:one)
  end

  test 'assisted mark is visible on the fiction page' do
    @pair.update!(ai_assist: 'assisted')

    get fiction_url(@fiction)

    assert_select 'p.author [aria-label=?]', MARK
    assert_select '#chapters-list [aria-label=?]', MARK
  end

  test 'assisted mark is visible in the reader' do
    @pair.update!(ai_assist: 'assisted')

    get chapter_url(@chapter)

    assert_select '[aria-label=?]', MARK
    assert_includes response.body, MARK
  end

  test 'none and unspecified pairs have no public badge' do
    get fiction_url(@fiction)

    assert_select '[aria-label=?]', MARK, count: 0

    @pair.update!(ai_assist: 'none')
    get fiction_url(@fiction)

    assert_select '[aria-label=?]', MARK, count: 0
  end

  test 'a two-team fiction marks only the assisted team' do
    other = scanlators(:two)
    FictionScanlator.create!(fiction: @fiction, scanlator: other, ai_assist: 'none')
    ChapterScanlator.create!(chapter: @chapter, scanlator: other)
    @pair.update!(ai_assist: 'assisted')

    get fiction_url(@fiction)

    assert_select 'p.author [aria-label=?]', MARK, count: 1
    assert_select '[aria-label=Переклад] [aria-label=?]', MARK, count: 1
    assert_select '[aria-label=Переклад] button', text: 'Two'
  end

  test 'an original stays unmarked even if the pair row says assisted' do
    FictionGenre.create!(fiction: @fiction, genre: genres(:original))
    @pair.update_columns(ai_assist: 'assisted')

    get fiction_url(@fiction)

    assert_select '[aria-label=?]', MARK, count: 0
  end

  test 'a guest sees the mark and a sign-in hint on the fiction page' do
    @pair.update!(ai_assist: 'assisted')

    get fiction_url(@fiction)

    assert_select 'p.author [aria-label=?]', MARK
    assert_select 'a[href=?]', new_user_session_path(return_to: fiction_path(@fiction)),
                  text: I18n.t('ai_translation_markers.public.guest_login')
    assert_includes response.body, GUEST_HINT
  end

  test 'a signed-in reader sees the mark without the guest hint' do
    @pair.update!(ai_assist: 'assisted')
    sign_in users(:user_two)

    get fiction_url(@fiction)

    assert_select 'p.author [aria-label=?]', MARK
    assert_not_includes response.body, GUEST_HINT
  end

  test 'the team catalog stays without the public mark' do
    @pair.update!(ai_assist: 'assisted')

    get scanlator_url(scanlators(:one))

    assert_select '[aria-label=?]', MARK, count: 0
  end

  test 'catalog cards stay without the public mark' do
    @pair.update!(ai_assist: 'assisted')

    get fictions_url

    assert_select '[aria-label=?]', MARK, count: 0
  end

  test 'rules say teams mark AI-assisted translations' do
    get rules_url

    assert_select 'p', text: /Команда позначає такий переклад міткою «З допомогою ШІ»/
    assert_select 'p', text: /Читач з акаунтом може сховати такі переклади зі своїх списків у налаштуваннях/
  end

  test 'rules say the AI filter hides fully marked works from lists' do
    get rules_url

    assert_select 'p', text: /Твір зникає зі списків, лише коли всі доступні переклади позначені/
    assert_select 'p', text: /Пряме посилання лишається/
  end
end
