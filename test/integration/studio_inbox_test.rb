# frozen_string_literal: true

require 'test_helper'

# Studio «Вхідні»: comments and paragraph-error reports in one list, filtered by Усі / Коментарі / Помилки.
class StudioInboxTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @owner = users(:user_one)
    Comment.create!(user: users(:user_two), commentable: fictions(:one), content: 'Текст коментаря')
    ParagraphReport.create!(
      user: users(:user_two), chapter: chapters(:one), block_index: 0,
      quote: 'Цитата для вхідних', digest: 'f' * ParagraphReport::DIGEST_LENGTH, message: 'Тут калька'
    )
    sign_in @owner
  end

  test 'the list holds comments and reports together' do
    get studio_section_path(section: 'inbox')

    assert_response :success
    assert_select 'p', text: /Текст коментаря/
    assert_select 'blockquote', text: /Цитата для вхідних/
  end

  test 'the comments filter hides reports' do
    get studio_section_path(section: 'inbox', filter: 'comments')

    assert_select 'p', text: /Текст коментаря/
    assert_select 'blockquote', count: 0
  end

  test 'the reports filter hides comments' do
    get studio_section_path(section: 'inbox', filter: 'reports')

    assert_select 'blockquote', text: /Цитата для вхідних/
    assert_select 'p', text: /Текст коментаря/, count: 0
  end

  test 'filter chips show counts and mark the active filter' do
    get studio_section_path(section: 'inbox', filter: 'reports')

    assert_select 'nav[aria-label="Фільтр вхідних"] a[aria-current=page]', text: /Помилки/
    assert_select 'nav[aria-label="Фільтр вхідних"] a', text: /Усі/
  end

  test 'an unknown filter falls back to all' do
    get studio_section_path(section: 'inbox', filter: 'bogus')

    assert_select 'blockquote', text: /Цитата для вхідних/
    assert_select 'nav[aria-label="Фільтр вхідних"] a[aria-current=page]', text: /Усі/
  end

  test 'a reader without report access gets no reports chip and the reports filter falls back' do
    sign_in users(:user_one_one_zero)

    get studio_section_path(section: 'inbox', filter: 'reports')

    assert_select 'nav[aria-label="Фільтр вхідних"] a', text: /Помилки/, count: 0
    assert_select 'h3', text: 'Поки що немає сповіщень про ваші твори'
  end

  test 'a long filtered list pages through the tab stream and keeps the filter' do
    11.times do |index|
      Comment.create!(user: users(:user_two), commentable: fictions(:one), content: "Коментар #{index}")
    end

    get studio_section_path(section: 'inbox', filter: 'comments')

    assert_select 'nav#pagy form[action=?]', tab_studio_path('notifications')
    assert_select 'nav#pagy input[name=filter][value=comments]'
  end

  test 'the reviews filter shows only fiction reviews and marks them with a badge' do
    review_comment = Comment.create!(
      user: users(:user_two), commentable: fictions(:one), content: 'Д' * FictionReview::MIN_LENGTH
    )
    FictionReview.create!(user: users(:user_two), fiction: fictions(:one), comment: review_comment)
    FictionRating.find_or_initialize_by(user: users(:user_two), fiction: fictions(:one)).update!(rating: 5)

    get studio_section_path(section: 'inbox', filter: 'reviews')

    assert_select 'span', text: 'Відгук'
    assert_select 'span', text: %r{★ 5/5}
    assert_select 'p', text: /Текст коментаря/, count: 0
  end

  test 'a filtered empty list says what is missing' do
    sign_in users(:user_one_one_zero)

    get studio_section_path(section: 'inbox', filter: 'comments')

    assert_select 'h3', text: 'Коментарів поки немає'
  end
end
