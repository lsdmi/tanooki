# frozen_string_literal: true

require 'test_helper'

class SuggestionTimingTest < ActiveSupport::TestCase
  setup do
    @io = StringIO.new
    @logger = ActiveSupport::Logger.new(@io)
  end

  test 'returns the block value' do
    result = Rails.stub(:logger, @logger) do
      Search::SuggestionTiming.measure(query: 'оверлорд') { :done }
    end

    assert_equal :done, result
  end

  test 'logs SQL count and timings without the query text' do
    query = 'секретнийзапит'
    Rails.stub(:logger, @logger) do
      Search::SuggestionTiming.measure(query:) { Fiction.count }
    end

    assert_match(/\[suggest-timing\] query_length=#{query.length} .* sql_count=[1-9]/, @io.string)
    assert_no_match(/секретнийзапит/, @io.string)
  end

  test 'logs zero OpenSearch time when no search ran' do
    Rails.stub(:logger, @logger) do
      Search::SuggestionTiming.measure(query: 'ab') { nil }
    end

    assert_match(/opensearch_ms=0 /, @io.string)
  end
end
