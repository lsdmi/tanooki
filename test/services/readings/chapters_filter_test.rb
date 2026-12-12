# frozen_string_literal: true

require 'test_helper'

module Readings
  class ChaptersFilterTest < ActiveSupport::TestCase
    test 'filters by query matching title or chapter number' do
      fiction = fictions(:one)
      scope = fiction.chapters.order(number: :desc)
      chapter = chapters(:one)

      assert_includes ChaptersFilter.new(scope, q: chapter.number.to_i.to_s).call, chapter
      assert_empty ChaptersFilter.new(scope, q: 'nonexistent-xyz-999').call
    end

    test 'filters by draft status and preserves url_params' do
      fiction = fictions(:one)
      scope = fiction.chapters.order(number: :desc)
      filter = ChaptersFilter.new(scope, status: 'draft', sort: 'oldest', q: 'test')

      assert_equal({ q: 'test', status: 'draft', sort: 'oldest' }, filter.url_params)
      assert_equal %i[all draft scheduled reports], filter.counts.keys
    end

    test 'reverses order for oldest sort' do
      fiction = fictions(:one)
      scope = fiction.chapters.order(id: :desc)
      desc_ids = ChaptersFilter.new(scope, sort: 'newest').call.pluck(:id)
      asc_ids = ChaptersFilter.new(scope, sort: 'oldest').call.pluck(:id)

      assert_equal desc_ids.reverse, asc_ids
    end
  end
end
