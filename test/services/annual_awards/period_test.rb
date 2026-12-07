# frozen_string_literal: true

require 'test_helper'

module AnnualAwards
  class PeriodTest < ActiveSupport::TestCase
    test 'range runs from Kyiv midnight to the next Kyiv midnight' do
      zone = Time.find_zone!('Europe/Kyiv')
      period = Period.new(year: 2026)

      assert_equal zone.local(2026, 1, 1), period.start_at
      assert_equal zone.local(2027, 1, 1), period.end_at
      assert_equal period.start_at...period.end_at, period.range
    end

    test 'is closed only once the next year has begun' do
      zone = Time.find_zone!('Europe/Kyiv')
      period = Period.new(year: 2026)

      assert_not period.closed?(now: zone.local(2026, 12, 31, 23, 59))
      assert period.closed?(now: zone.local(2027, 1, 1))
    end

    test 'accepts years from the first year up to the current one' do
      now = Time.find_zone!('Europe/Kyiv').local(2026, 12, 7)

      assert Period.valid_year?(2023, now:)
      assert Period.valid_year?(2026, now:)
    end

    test 'rejects years outside that span and non-integer years' do
      now = Time.find_zone!('Europe/Kyiv').local(2026, 12, 7)

      assert_not Period.valid_year?(2027, now:)
      assert_not Period.valid_year?(2022, now:)
      assert_not Period.valid_year?('2026', now:)
    end
  end
end
