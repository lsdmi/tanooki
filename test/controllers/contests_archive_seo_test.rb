# frozen_string_literal: true

require 'test_helper'

class ContestsArchiveSeoTest < ActionDispatch::IntegrationTest
  test 'archive show lists other public archives' do
    other = contests(:judging)
    other.update!(
      slug: 'ii-konkurs-ranobe',
      title: 'II конкурс ранобе',
      tagline: 'Переклади, архів',
      results_published_at: 1.day.ago
    )

    get contest_path(contests(:results))

    assert_response :success
    assert_select '#other-archives a[href=?]', contest_path(other), text: other.title
    assert_select '#other-archives a[href=?]', rules_path(anchor: 'contest-rules')
  end

  test 'archive show rules section links to site contest rules' do
    get contest_path(contests(:results))

    assert_response :success
    assert_select '#rules a[href=?]', rules_path(anchor: 'contest-rules'),
                  text: I18n.t('contests.show.rules.site_rules_link')
  end

  test 'guest archive show does not preload a page background' do
    get contest_path(contests(:results))

    assert_response :success
    assert_select 'head link[rel="preload"][as="image"][href*="annual_awards_background"]', count: 0
    assert_select '.home-backdrop', count: 0
  end
end
