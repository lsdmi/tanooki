# frozen_string_literal: true

require 'test_helper'

class LayoutNewYearTest < ActionDispatch::IntegrationTest
  test 'browse pages show a light New Year atmosphere in season' do
    travel_to Time.zone.local(2026, 12, 20, 12) do
      get privacy_path
    end

    assert_response :success
    assert_select 'body.new-year-atmosphere'
    assert_select '#page-background.new-year-field .new-year-snow span',
                  count: Ui::NewYearAtmosphereComponent::FLAKE_COUNT
  end

  test 'home shows the same New Year atmosphere in season' do
    travel_to Time.zone.local(2026, 12, 20, 12) do
      Search::TagCounts.stub(:call, {}) { get root_path }
    end

    assert_response :success
    assert_select 'body.new-year-atmosphere'
    assert_select '.home-theme.min-h-screen.bg-page'
  end

  test 'browse pages load the New Year stylesheet in season' do
    travel_to Time.zone.local(2026, 12, 20, 12) do
      get privacy_path
    end

    assert_select 'link[rel="stylesheet"][href*="new_year"]'
  end

  test 'chapter reader omits the New Year atmosphere' do
    travel_to Time.zone.local(2026, 12, 20, 12) do
      get chapter_path(chapters(:one))
    end

    assert_response :success
    assert_select 'body.new-year-atmosphere', count: 0
    assert_select '.new-year-snow', count: 0
  end

  test 'browse pages omit the New Year atmosphere outside the season' do
    travel_to Time.zone.local(2026, 7, 2, 12) do
      get privacy_path
    end

    assert_response :success
    assert_select 'body.new-year-atmosphere', count: 0
    assert_select '.new-year-snow', count: 0
  end
end
