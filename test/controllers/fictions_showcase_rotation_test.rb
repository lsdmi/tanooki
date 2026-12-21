# frozen_string_literal: true

require 'test_helper'

class FictionsShowcaseRotationTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    sign_in users(:user_one)
    Rails.cache.delete(Fictions::IndexShowcase::CACHE_KEY)
    season = ShowcaseSeason.create!(name: 'Q1 2027', current: true)
    season.entries.create!(fiction: fictions(:one), position: 1)
    season.entries.create!(fiction: fictions(:two), position: 2)
    [fictions(:one), fictions(:two)].each do |fiction|
      fiction.banner.attach(showcase_banner_upload)
      fiction.lettering.attach(showcase_lettering_upload)
    end
  end

  test 'another showcase work redirects without a query param' do
    post next_fiction_showcase_fictions_path

    assert_redirected_to fictions_path
    follow_redirect!

    assert_response :success
    assert_equal '/fictions', path
  end

  test 'previous showcase work redirects without a query param' do
    post prev_fiction_showcase_fictions_path

    assert_redirected_to fictions_path
    follow_redirect!

    assert_response :success
    assert_equal '/fictions', path
  end

  test 'chosen showcase work redirects without a query param' do
    post goto_fiction_showcase_fictions_path, params: { index: 1 }

    assert_redirected_to fictions_path
    follow_redirect!

    assert_response :success
    assert_equal '/fictions', path
  end

  test 'rotate request returns only the next showcase strip' do
    post next_fiction_showcase_fictions_path, headers: { 'X-Showcase-Rotate' => '1' }

    assert_select '#main-content', count: 0
    assert_select '.fictions-showcase-strip'
    assert_select '[data-showcase-index="1"]'
  end
end
