# frozen_string_literal: true

require 'test_helper'

class HomeSiteAnnouncementTest < ActionDispatch::IntegrationTest
  setup do
    SiteAnnouncement.delete_all
    @row = SiteAnnouncement.create!(
      slug: 'home-banner', title: 'Підсумки 2026 уже скоро', cta_label: 'Дивитись', cta_path: '/awards/2026',
      starts_at: 1.hour.ago, ends_at: 1.week.from_now, priority: 5, audience: 'everyone'
    )
  end

  test 'home shows the active announcement' do
    get root_url

    assert_response :success
    assert_select 'aside', text: /Підсумки 2026/
    assert_select 'aside', text: /Новина/
  end

  test 'home places the announcement between popular and new releases' do
    get root_url

    assert_operator response.body.index('Підсумки 2026'), :>, response.body.index('home-popular-ranobe')
    assert_operator response.body.index('home-recently-updated'), :>, response.body.index('Підсумки 2026')
  end

  test 'home shows hit kicker for hit campaigns' do
    @row.update!(kind: 'hit')

    get root_url

    assert_response :success
    assert_select 'aside', text: /Хіт/
  end

  test 'home shows holiday kicker for holiday campaigns' do
    @row.update!(kind: 'holiday')

    get root_url

    assert_response :success
    assert_select 'aside', text: /Свято/
  end

  test 'home shows awards kicker for awards campaigns' do
    @row.update!(kind: 'awards')

    get root_url

    assert_response :success
    assert_select 'aside', text: /Підсумки/
  end

  test 'home announcement omits the dismiss control' do
    get root_url

    assert_select 'aside form', count: 0
    assert_select 'aside button', count: 0
  end

  test 'home announcement links only the campaign action' do
    get root_url

    assert_select 'aside a', count: 1
    assert_select 'aside a[href=?]', @row.cta_path, text: /Дивитись/
  end
end
