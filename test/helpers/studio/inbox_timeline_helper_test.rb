# frozen_string_literal: true

require 'test_helper'

module Studio
  class InboxTimelineHelperTest < ActionView::TestCase
    test 'a week in the current year omits the year' do
      travel_to Date.new(2026, 12, 11) do
        assert_equal '15–21 червня', inbox_week_label(Date.new(2026, 6, 15))
        assert_equal '29 червня – 5 липня', inbox_week_label(Date.new(2026, 6, 29))
      end
    end

    test 'a week in a past year keeps the year' do
      travel_to Date.new(2026, 12, 11) do
        assert_equal '7–13 липня 2025 р.', inbox_week_label(Date.new(2025, 7, 7))
      end
    end

    test 'the rail month is a short name without the dot' do
      assert_equal 'черв', inbox_rail_month(Date.new(2026, 6, 17))
    end
  end
end
