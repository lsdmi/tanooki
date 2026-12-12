# frozen_string_literal: true

require 'test_helper'

module Studio
  class PostsFilterTest < ActiveSupport::TestCase
    test 'filters by query matching title' do
      scope = Publication.all
      publication = Publication.first

      assert_includes PostsFilter.new(scope, q: publication.title[0..5]).call, publication
      assert_empty PostsFilter.new(scope, q: 'nonexistent-xyz-999').call
    end

    test 'preserves url_params and returns status counts' do
      filter = PostsFilter.new(Publication.all, status: 'draft', sort: 'popular', q: 'новина')

      assert_equal({ q: 'новина', status: 'draft', sort: 'popular' }, filter.url_params)
      assert_equal %i[all published draft], filter.counts.keys
    end

    test 'sorts by popular and title' do
      scope = Publication.all
      popular_views = PostsFilter.new(scope, sort: 'popular').call.pluck(:views)
      titles = PostsFilter.new(scope, sort: 'title').call.pluck(:title)

      assert_equal popular_views.sort.reverse, popular_views
      assert_equal titles.sort, titles
    end
  end
end
