# frozen_string_literal: true

require 'test_helper'

class StudioSectionUrlsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup { sign_in users(:user_one) }

  test 'section URL renders the matching tab as active' do
    get studio_section_path(section: 'inbox')

    assert_response :success
    assert_select '#notifications-tab[aria-current=page]'
    assert_select '#writings-tab[aria-current=page]', count: 0
  end

  test 'legacy ?tab= still renders the same section' do
    get studio_index_path(tab: 'teams')

    assert_response :success
    assert_select '#teams-tab[aria-current=page]'
  end

  test 'bare studio opens the works list' do
    get studio_index_path

    assert_response :success
    assert_select '#writings-tab[aria-current=page]'
    assert_select '#overview-tab', count: 0
  end

  test 'the removed overview ?tab= link opens the works list' do
    get studio_index_path(tab: 'overview')

    assert_response :success
    assert_select '#writings-tab[aria-current=page]'
  end

  test 'section links carry their slug for the URL sync' do
    get studio_index_path

    assert_select '#teams-tab[data-slug=teams][data-turbo-stream]'
    assert_select '#notifications-tab[data-slug=inbox]'
    assert_select '#writings-tab[data-slug=works]'
  end

  test 'the navigation groups sections under their labels' do
    get studio_index_path

    assert_select '#default-tab p', text: 'Робота'
    assert_select '#default-tab p', text: 'Особисте'
    assert_select '#default-tab p', text: 'Гра'
  end

  test 'the inbox sits above the groups, with no Активність label' do
    get studio_index_path

    assert_select '#default-tab p', text: 'Активність', count: 0
    assert_select '#notifications-tab'
  end

  test 'the phone navigation is a single scrolling switcher' do
    get studio_index_path

    assert_select '#default-tab.overflow-x-auto'
    assert_select '#writings-tab'
  end
end
