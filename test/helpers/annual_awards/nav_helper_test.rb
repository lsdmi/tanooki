# frozen_string_literal: true

require 'test_helper'

module AnnualAwards
  class NavHelperTest < ActionView::TestCase
    include AnnualAwards::NavHelper

    test 'latest closed year is absent while the first site year is still open' do
      now = Time.find_zone!('Europe/Kyiv').local(2023, 6, 1)

      assert_nil latest_annual_awards_year(now:)
    end

    test 'latest closed year is the previous calendar year once it has closed' do
      now = Time.find_zone!('Europe/Kyiv').local(2027, 1, 1)

      assert_equal 2026, latest_annual_awards_year(now:)
    end
  end
end
