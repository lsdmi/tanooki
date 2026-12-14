# frozen_string_literal: true

require 'test_helper'

module Search
  class SuggestionsControllerTest < ActionDispatch::IntegrationTest
    setup { Search::SuggestionsController::RESULT_CACHE.clear }
    teardown { Search::SuggestionsController::RESULT_CACHE.clear }

    test 'repeated query within the TTL is served from cache without a second OpenSearch call' do
      calls = 0
      Fictions::Search.stub(:ids, lambda { |_q, **|
        calls += 1
        []
      }) do
        get search_suggestions_path(q: 'кешхіт')
        get search_suggestions_path(q: 'КЕШХІТ')
      end

      assert_response :success
      assert_equal 1, calls
    end

    test 'cache key separates 18+ visibility so the same query is recomputed for adult readers' do
      calls = 0
      Fictions::Search.stub(:ids, lambda { |_q, **|
        calls += 1
        []
      }) do
        get search_suggestions_path(q: 'вікбез')
        get search_suggestions_path(q: 'вікбез')
        get search_suggestions_path(q: 'вікбез', include_eighteen: '1')
      end

      assert_equal 2, calls
    end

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

    test 'shows hidden 18+ notice when 18+ fiction matches and 18+ is off' do
      adult = fictions(:one)
      adult.update!(content_rating: :eighteen)

      Fictions::Search.stub(:ids, ->(_q, **) { [adult.id] }) do
        get search_suggestions_path(q: 'вино')
      end

      assert_response :success
      assert_includes response.body, I18n.t('fiction_lists.empty.hidden_eighteen_notice')
      assert_includes response.body, 'include_eighteen=1'
    end

    test 'hides 18+ notice when 18+ is enabled' do
      adult = fictions(:one)
      adult.update!(content_rating: :eighteen)

      Fictions::Search.stub(:ids, ->(_q, **) { [adult.id] }) do
        get search_suggestions_path(q: 'вино', include_eighteen: '1')
      end

      assert_response :success
      assert_not_includes response.body, I18n.t('fiction_lists.empty.hidden_eighteen_notice')
    end
  end
end
