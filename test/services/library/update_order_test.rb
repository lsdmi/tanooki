# frozen_string_literal: true

require 'test_helper'

module Library
  class UpdateOrderTest < ActiveSupport::TestCase
    Fiction = Struct.new(:last_chapter_at)
    Reading = Struct.new(:name, :fiction)

    test 'the fiction updated last leads' do
      old = reading('old', 3.days.ago)
      fresh = reading('fresh', 1.hour.ago)

      assert_equal [fresh, old], UpdateOrder.call([old, fresh])
    end

    test 'fictions without a chapter date sink' do
      none = reading('none', nil)
      dated = reading('dated', 1.day.ago)

      assert_equal [dated, none], UpdateOrder.call([none, dated])
    end

    test 'equal dates keep the order of the reading history' do
      at = 1.day.ago
      readings = %w[a b c].map { |name| reading(name, at) }

      assert_equal readings, UpdateOrder.call(readings)
    end

    private

    def reading(name, at) = Reading.new(name, Fiction.new(at))
  end
end
