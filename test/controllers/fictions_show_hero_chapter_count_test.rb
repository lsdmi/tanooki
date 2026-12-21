# frozen_string_literal: true

require 'test_helper'

class FictionsShowHeroChapterCountTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    sign_in users(:user_one)
    @fiction = fictions(:one)
  end

  test 'hero shows translated chapters out of the known total while the translation is open' do
    @fiction.update!(chapter_count: 160, expected_chapters: 2334, last_chapter_at: 3.days.ago, completed_at: nil)

    get fiction_url(@fiction)

    assert_response :success
    assert_select 'section[aria-labelledby="fiction-title"] li', text: %r{2 / 2334}
    assert_select 'section[aria-labelledby="fiction-title"]', text: /160 розділів/, count: 0
  end

  test 'open translation explains the known chapter total' do
    @fiction.update!(chapter_count: 160, expected_chapters: 2334, last_chapter_at: 3.days.ago, completed_at: nil)

    get fiction_url(@fiction)

    assert_select 'section[aria-labelledby="fiction-title"] button[aria-label=?][aria-expanded=false]',
                  'Про загальну кількість розділів', text: '?'
    assert_select '#fiction-chapter-total-hint[hidden]',
                  text: /Загальна кількість розділів встановлюється командою/
  end

  test 'hero chapter count is the live count when expected is unknown' do
    @fiction.update!(chapter_count: 307, expected_chapters: nil, last_chapter_at: nil)

    get fiction_url(@fiction)

    assert_response :success
    assert_select 'section[aria-labelledby="fiction-title"] li', text: '2 розділи'
  end

  test 'hero chapter count stays the live count when the translation is finished' do
    @fiction.update!(expected_chapters: 5, completed_at: Time.current)

    get fiction_url(@fiction)

    assert_response :success
    assert_select 'section[aria-labelledby="fiction-title"] li', text: '2 розділи'
    assert_select 'section[aria-labelledby="fiction-title"]', text: %r{2 / 5}, count: 0
  end

  test 'finished translation hides the known-total hint' do
    @fiction.update!(expected_chapters: 5, completed_at: Time.current)

    get fiction_url(@fiction)

    assert_select 'button[aria-label=?]', 'Про загальну кількість розділів', count: 0
  end
end
