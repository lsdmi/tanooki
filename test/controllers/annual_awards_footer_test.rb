# frozen_string_literal: true

require 'test_helper'

class AnnualAwardsFooterTest < ActionDispatch::IntegrationTest
  test 'footer links to the latest closed awards year' do
    travel_to kyiv(2027, 1, 1) do
      get root_url
    end

    assert_select 'footer nav[aria-label="Читати"] a[href=?]', annual_awards_path(year: 2026), text: 'Підсумки'
  end

  test 'footer omits the open year and points at the previous closed one' do
    travel_to kyiv(2026, 12, 8) do
      get root_url
    end

    assert_select 'footer nav[aria-label="Читати"] a[href=?]', annual_awards_path(year: 2025), text: 'Підсумки'
    assert_select 'footer a[href=?]', annual_awards_path(year: 2026), count: 0
  end

  test 'footer omits awards while no year has closed' do
    travel_to kyiv(2023, 6, 1) do
      get root_url
    end

    assert_select 'footer a[href=?]', annual_awards_path(year: 2023), count: 0
    assert_select 'footer', text: /Підсумки/, count: 0
  end

  private

  def kyiv(*)
    Time.find_zone!('Europe/Kyiv').local(*)
  end
end
