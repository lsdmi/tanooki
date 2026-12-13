# frozen_string_literal: true

require 'test_helper'

module Fictions
  class SearchTest < ActiveSupport::TestCase
    test 'ids returns empty array for short queries without hitting OpenSearch' do
      called = false
      Fiction.stub(:search, ->(*) { called = true }) do
        assert_equal [], Fictions::Search.ids('а')
        assert_equal [], Fictions::Search.ids('  ')
      end
      assert_not called
    end

    test 'ids returns ordered integer ids from hits' do
      fake_results = Struct.new(:hits).new([{ '_id' => '42' }, { '_id' => '7' }])

      Fiction.stub(:search, ->(*) { fake_results }) do
        assert_equal [42, 7], Fictions::Search.ids('монолог')
      end
    end

    test 'ids passes word_start fields, misspellings, and load false' do
      captured = nil
      fake_results = Struct.new(:hits).new([])

      Fiction.stub(:search, lambda { |query, **options|
        captured = [query, options]
        fake_results
      }) do
        Fictions::Search.ids('монолог')
      end

      assert_equal 'монолог', captured[0]
      assert_equal Fictions::Search::DEFAULT_FIELDS, captured[1][:fields]
      assert_not(captured[1][:load])
    end

    test 'short queries (1-3 characters) disable fuzzy matching' do
      captured = nil
      fake_results = Struct.new(:hits).new([])

      Fiction.stub(:search, lambda { |_query, **options|
        captured = options[:misspellings]
        fake_results
      }) do
        Fictions::Search.ids('чар')
      end

      assert_not captured
    end

    test 'queries of 7 or more characters allow two typos' do
      captured = nil
      fake_results = Struct.new(:hits).new([])

      Fiction.stub(:search, lambda { |_query, **options|
        captured = options[:misspellings]
        fake_results
      }) do
        Fictions::Search.ids('монолгю трав')
      end

      assert_equal Fictions::Search::WIDE_MISSPELLINGS, captured
    end

    test 'queries of 4 to 6 characters keep one typo' do
      captured = nil
      fake_results = Struct.new(:hits).new([])

      Fiction.stub(:search, lambda { |_query, **options|
        captured = options[:misspellings]
        fake_results
      }) do
        Fictions::Search.ids('монол')
      end

      assert_equal Fictions::Search::DEFAULT_MISSPELLINGS, captured
    end

    test 'ids returns nil on OpenSearch connection error so callers can fall back' do
      Fiction.stub(:search, ->(*) { raise Faraday::ConnectionFailed, 'down' }) do
        assert_nil Fictions::Search.ids('монолог')
      end
    end

    test 'records returns loaded fictions and passes includes' do
      fiction = fictions(:one)
      captured = nil

      Fiction.stub(:search, lambda { |_query, **options|
        captured = options
        [fiction]
      }) do
        assert_equal [fiction], Fictions::Search.records('монолог', limit: 5, includes: [:scanlators])
      end

      assert(captured[:load])
      assert_equal [:scanlators], captured[:includes]
    end

    test 'merges custom where with searchkick_active_where' do
      captured = nil
      fake_results = Struct.new(:hits).new([])

      Fiction.stub(:search, lambda { |_query, **options|
        captured = options[:where]
        fake_results
      }) do
        Fictions::Search.ids('монолог', where: { licensed: true })
      end

      assert_equal({ _and: [Fiction.searchkick_active_where, { licensed: true }] }, captured)
    end
  end
end
