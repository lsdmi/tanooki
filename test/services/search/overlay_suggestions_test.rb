# frozen_string_literal: true

require 'test_helper'

module Search
  class OverlaySuggestionsTest < ActiveSupport::TestCase
    test 'returns fictions via Fictions::Search.ids intersected with fiction_scope' do
      fiction = fictions(:one)

      Fictions::Search.stub(:ids, ->(_q, **) { [fiction.id] }) do
        result = Search::OverlaySuggestions.call(query: fiction.title.first(4), fiction_scope: Fiction.all)

        assert_includes result.fictions, fiction
      end
    end

    test 'falls back to SQL LIKE when OpenSearch is unavailable' do
      fiction = fictions(:one)

      Fictions::Search.stub(:ids, ->(_q, **) {}) do
        result = Search::OverlaySuggestions.call(query: fiction.title.first(4), fiction_scope: Fiction.all)

        assert_includes result.fictions, fiction
      end
    end

    test 'matches site features from static dictionary' do
      Fictions::Search.stub(:ids, ->(_q, **) { [] }) do
        result = Search::OverlaySuggestions.call(query: 'покемон', fiction_scope: Fiction.all)

        titles = result.site_features.map { |f| f[:title] }

        assert_equal ['Покемони'], titles
      end
    end

    test 'respects fiction_scope for 18+ filtering' do
      adult = fictions(:one)

      Fictions::Search.stub(:ids, ->(_q, **) { [adult.id] }) do
        result = Search::OverlaySuggestions.call(query: adult.title.first(4), fiction_scope: Fiction.none)

        assert_empty result.fictions
      end
    end
  end
end
