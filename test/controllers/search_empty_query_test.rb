# frozen_string_literal: true

require 'test_helper'

class SearchEmptyQueryTest < ActionDispatch::IntegrationTest
  include SearchControllerTesting

  test 'a full-page search with no results is counted once' do
    assert_difference -> { SearchEmptyQuery.where(query: 'неіснуючий твір').sum(:count) }, 1 do
      search_with_no_results { get search_index_url, params: { search: ['неіснуючий твір'] } }
    end
  end

  test 'turbo frame refreshes of the same search are not counted again' do
    search_with_no_results do
      get search_index_url, params: { search: ['неіснуючий твір'] }, headers: { 'Turbo-Frame' => 'fictions-section' }
    end

    assert_equal 0, SearchEmptyQuery.where(query: 'неіснуючий твір').sum(:count)
  end

  private

  def search_with_no_results(&)
    with_stubbed_tag_counts do
      YoutubeVideo.stub(:search, stubbed_search_results(YoutubeVideo.none)) do
        Publication.stub(:search, stubbed_search_results(Publication.none)) do
          Fiction.stub(:search, stubbed_search_results(Fiction.none), &)
        end
      end
    end
  end
end
