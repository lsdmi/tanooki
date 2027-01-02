# frozen_string_literal: true

require 'test_helper'

module Fictions
  class IndexContinueReadingTest < ActiveSupport::TestCase
    include ContinueReadingHelper

    test 'returns nothing for a guest' do
      assert_equal [], IndexContinueReading.call(user: nil)
    end

    test 'hides the rail when the reader has fewer than eight works' do
      readings = IndexContinueReading.call(user: users(:user_one))

      assert_equal [], readings
    end

    test 'returns recent works once the reader has eight' do
      seed_continue_readings(users(:user_one), IndexContinueReading::MIN_COUNT)

      readings = IndexContinueReading.call(user: users(:user_one))

      assert_equal IndexContinueReading::MIN_COUNT, readings.size
    end

    test 'hiding AI translations still keeps an in-progress AI-only work' do
      seed_continue_readings(users(:user_one), IndexContinueReading::MIN_COUNT)
      fiction = users(:user_one).readings.active.first.fiction
      FictionScanlator.find_by!(fiction:).update!(ai_assist: 'assisted')
      filter = ContentFilters::Preference.new(hide_ai_translations: true)

      readings = IndexContinueReading.call(user: users(:user_one), filter:)

      assert_includes readings.map(&:fiction_id), fiction.id
    end
  end
end
