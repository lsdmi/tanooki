# frozen_string_literal: true

require 'test_helper'

module Search
  class EmptyQueryLogTest < ActiveSupport::TestCase
    DAY = Date.new(2026, 12, 5)

    test 'counts repeated empty searches per day in normalized form' do
      EmptyQueryLog.record('  Оверлорд  ', on: DAY)
      EmptyQueryLog.record('оверлорд', on: DAY)

      row = SearchEmptyQuery.find_by!(day: DAY, query: 'оверлорд')

      assert_equal 2, row.count
    end

    test 'keeps a separate row for each day' do
      EmptyQueryLog.record('відьма', on: DAY)
      EmptyQueryLog.record('відьма', on: DAY + 1)

      assert_equal 2, SearchEmptyQuery.where(query: 'відьма').count
      assert_equal [1, 1], SearchEmptyQuery.where(query: 'відьма').pluck(:count)
    end

    test 'ignores blank queries' do
      assert_no_difference -> { SearchEmptyQuery.count } do
        EmptyQueryLog.record('   ', on: DAY)
      end
    end

    test 'truncates long queries to the column length' do
      EmptyQueryLog.record('а' * 200, on: DAY)

      assert_equal EmptyQueryLog::MAX_LENGTH, SearchEmptyQuery.find_by!(day: DAY).query.length
    end

    test 'a failing write is logged and never raised into the search' do
      failing = ->(*) { raise ActiveRecord::StatementInvalid, 'boom' }

      SearchEmptyQuery.connection.stub(:execute, failing) do
        assert_nothing_raised { EmptyQueryLog.record('відьма', on: DAY) }
      end
    end
  end
end
