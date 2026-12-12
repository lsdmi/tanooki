# frozen_string_literal: true

require 'test_helper'

module Chapters
  class FormHelperTest < ActionView::TestCase
    include FormHelper

    test 'show_chapter_draft_save? is true for new records' do
      assert show_chapter_draft_save?(Chapter.new)
    end

    test 'show_chapter_draft_save? is true for drafts' do
      chapter = chapters(:one)
      chapter.status = :draft

      assert show_chapter_draft_save?(chapter)
    end

    test 'show_chapter_draft_save? is false for published chapters' do
      assert_not show_chapter_draft_save?(chapters(:one))
    end

    test 'show_chapter_unpublish? is true for persisted published chapters' do
      assert show_chapter_unpublish?(chapters(:one))
    end

    test 'show_chapter_unpublish? is false for new chapters' do
      assert_not show_chapter_unpublish?(Chapter.new)
    end

    test 'show_chapter_unpublish? is false for drafts' do
      chapter = chapters(:one)
      chapter.status = :draft

      assert_not show_chapter_unpublish?(chapter)
    end

    test 'publish time options cover every minute of the day in 24h labels' do
      values = chapter_publish_time_select_options.map(&:last)

      assert_equal 1440, values.size
      assert_equal '00:00', values.first
      assert_equal '23:59', values.last
    end

    test 'publish time options include a middle-of-hour minute' do
      values = chapter_publish_time_select_options.map(&:last)

      assert_includes values, '19:47'
    end

    test 'publish time options keep an off-grid selected time' do
      options = chapter_publish_time_select_options('12:34:56')

      assert_equal 1441, options.size
      assert_equal ['12:34:56', '12:34:56'], options.first
    end
  end
end
