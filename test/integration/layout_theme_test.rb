# frozen_string_literal: true

require 'test_helper'

class LayoutThemeTest < ActionDispatch::IntegrationTest
  test 'site layout stays dark without a theme toggle' do
    cookies[:color_theme] = 'light'
    cookies[:reader_theme] = 'light'

    get privacy_path

    assert_response :success
    assert_select 'html.dark'
    assert_select 'html[data-reader-theme-page=false]'
  end

  test 'site layout omits the theme toggle and keeps the dark theme color' do
    cookies[:color_theme] = 'light'
    cookies[:reader_theme] = 'light'

    get privacy_path

    assert_select '#theme-toggle', count: 0
    assert_select "meta[name='theme-color'][content='#18181b']"
  end

  test 'reader can render light from its own cookie' do
    cookies[:reader_theme] = 'light'

    get chapter_path(chapters(:one))

    assert_response :success
    assert_select 'html.dark', count: 0
    assert_select 'html[data-reader-theme-page=true]'
  end

  test 'reader light cookie sets the light theme color' do
    cookies[:reader_theme] = 'light'

    get chapter_path(chapters(:one))

    assert_select "meta[name='theme-color'][content='#fafaf9']"
  end

  test 'reader light cookie does not light the catalog' do
    cookies[:reader_theme] = 'light'
    cookies[:color_theme] = 'light'

    get fictions_path

    assert_response :success
    assert_select 'html.dark'
    assert_select '#theme-toggle', count: 0
  end
end
