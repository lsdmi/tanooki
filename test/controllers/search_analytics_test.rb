# frozen_string_literal: true

require 'test_helper'

class SearchAnalyticsTest < ActionDispatch::IntegrationTest
  include SearchControllerTesting

  test 'a full-page search renders one search marker with the query and the total' do
    with_empty_search do
      get search_index_url, params: { search: ['неіснуючий твір'] }
    end

    assert_select '[data-search-analytics][data-results="0"][data-source="search_page"]', count: 1
    assert_select '[data-search-analytics][data-term=?]', 'неіснуючий твір'
  end

  test 'result links carry the type and position for the click event' do
    with_fiction_results do
      get search_index_url, params: { search: ['test'] }
    end

    assert_select 'a[data-search-result="fiction"][data-search-position="1"][data-search-source="search_page"]'
  end

  test 'no search marker without a query' do
    get search_index_url

    assert_select '[data-search-analytics]', count: 0
  end

  test 'no search marker when OpenSearch is unavailable' do
    with_tag_counts_and_opensearch_down do
      get search_index_url, params: { search: ['test'] }
    end

    assert_select '[data-search-analytics]', count: 0
  end

  test 'the catalog search marks its results as storage searches' do
    get alphabetical_fictions_url, params: { q: 'zzz-неіснуючий-твір' }

    assert_select '[data-search-analytics][data-results="0"][data-source="storage"]', count: 1
  end

  test 'catalog result links carry click attributes only while searching' do
    get alphabetical_fictions_url, params: { q: fictions(:one).title }

    assert_select 'a[data-search-result="fiction"][data-search-source="storage"]'

    get alphabetical_fictions_url

    assert_select 'a[data-search-result]', count: 0
  end

  test 'the catalog without a query renders no search marker' do
    get alphabetical_fictions_url

    assert_select '[data-search-analytics]', count: 0
  end

  private

  def with_empty_search(&)
    with_stubbed_tag_counts do
      YoutubeVideo.stub(:search, stubbed_search_results(YoutubeVideo.none)) do
        Publication.stub(:search, stubbed_search_results(Publication.none)) do
          Fiction.stub(:search, stubbed_search_results(Fiction.none), &)
        end
      end
    end
  end

  def with_fiction_results(&)
    with_stubbed_tag_counts do
      YoutubeVideo.stub(:search, stubbed_search_results(YoutubeVideo.none)) do
        Publication.stub(:search, stubbed_search_results(Publication.none)) do
          Fiction.stub(:search, stubbed_search_results(Fiction.limit(1)), &)
        end
      end
    end
  end

  def with_tag_counts_and_opensearch_down(&)
    with_stubbed_tag_counts do
      with_opensearch_unavailable(&)
    end
  end
end
