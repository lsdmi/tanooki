# frozen_string_literal: true

require 'test_helper'

module Search
  class SuggestionsControllerTest < ActionDispatch::IntegrationTest
    test 'renders empty state for short query' do
      get search_suggestions_path(q: 'а')

      assert_response :success
      assert_includes response.body, 'search-overlay-results'
    end

    test 'renders grouped suggestions for valid query' do
      fiction = fictions(:one)

      Fictions::Search.stub(:ids, ->(_q, **) { [fiction.id] }) do
        get search_suggestions_path(q: fiction.title.first(4))
      end

      assert_response :success
      assert_includes response.body, fiction.title
      assert_includes response.body, 'у Сховищі'
    end

    test 'logs empty query when nothing matches' do
      logged = nil

      Fictions::Search.stub(:ids, ->(_q, **) { [] }) do
        Search::EmptyQueryLog.stub(:record, ->(q) { logged = q }) do
          get search_suggestions_path(q: 'zzzznonexistent999')
        end
      end

      assert_response :success
      assert_equal 'zzzznonexistent999', logged
      assert_includes response.body, 'Нічого не знайдено'
    end
  end
end
