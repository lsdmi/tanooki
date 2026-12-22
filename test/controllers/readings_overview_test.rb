# frozen_string_literal: true

require 'test_helper'

class ReadingsOverviewTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @fiction = fictions(:one)
    @owner = users(:user_one)
    ReadingChapterRead.where(fiction: @fiction).delete_all
  end

  test 'readings show includes a compact overview when shelf data exists' do
    ReadingProgress.where(fiction: @fiction, user: users(:user_two)).delete_all
    ReadingProgress.create!(
      user: users(:user_two),
      fiction: @fiction,
      chapter: chapters(:one),
      status: :active
    )
    sign_in @owner

    get reading_path(@fiction)

    assert_response :success
    assert_select 'section[aria-label=?]', I18n.t('studio.work_dashboard.title')
    assert_match(/читають/i, response.body)
  end

  test 'readings show hides overview when there is nothing to show' do
    ReadingProgress.where(fiction: @fiction).delete_all
    ParagraphReport.joins(:chapter).where(chapters: { fiction_id: @fiction.id }).delete_all
    Comment.where(commentable: @fiction).delete_all
    Comment.where(commentable_type: 'Chapter', commentable_id: @fiction.chapters.select(:id)).delete_all
    sign_in @owner

    get reading_path(@fiction)

    assert_response :success
    assert_select 'section[aria-label=?]', I18n.t('studio.work_dashboard.title'), count: 0
  end
end
