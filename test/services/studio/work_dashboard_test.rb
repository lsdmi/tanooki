# frozen_string_literal: true

require 'test_helper'

module Studio
  class WorkDashboardTest < ActiveSupport::TestCase
    setup do
      @fiction = fictions(:one)
      @user = users(:user_one)
      ReadingChapterRead.where(fiction: @fiction).delete_all
      @dashboard = WorkDashboard.new(fiction: @fiction, user: @user)
    end

    test 'reports total sums open paragraph reports for the fiction' do
      assert_equal 0, @dashboard.open_reports_total
    end

    test 'sparse funnel when no event completions exist' do
      assert_predicate @dashboard, :sparse_funnel?
    end

    test 'chapter rows include views for listed chapters' do
      assert(@dashboard.chapter_rows.all? { |row| row.views >= 0 })
    end

    test 'first chapter drop ratio is nil' do
      seed_reader_drop

      assert_nil chapter_row_for(listed_pair.first).drop_ratio
    end

    test 'chapter drop ratio is positive when readers fall' do
      seed_reader_drop

      assert_in_delta 0.5, chapter_row_for(listed_pair.second).drop_ratio, 0.001
    end

    test 'chapter rows count distinct readers' do
      seed_reader_drop

      assert_equal 2, chapter_row_for(listed_pair.first).readers
      assert_equal 1, chapter_row_for(listed_pair.second).readers
    end

    test 'notable drop names the neighbouring chapters' do
      seed_reader_drop
      drop = fresh_dashboard.notable_drops.first

      assert_equal listed_pair.first.id, drop.previous_chapter.id
      assert_equal listed_pair.second.id, drop.chapter.id
    end

    test 'notable drop records reader counts' do
      seed_reader_drop
      drop = fresh_dashboard.notable_drops.first

      assert_equal 2, drop.previous_readers
      assert_equal 1, drop.readers
    end

    private

    def listed_pair
      @listed_pair ||= Library::ChapterCatalog.ordered_chapters(@fiction, viewer: @user).limit(2).to_a
    end

    def seed_reader_drop
      skip 'need two listed chapters' if listed_pair.size < 2

      record_read(users(:user_two), listed_pair.first, 'scroll')
      record_read(users(:user_two), listed_pair.second, 'scroll')
      record_read(users('user_101'), listed_pair.first, 'next')
    end

    def record_read(user, chapter, source)
      ReadingChapterRead.create!(user:, fiction: @fiction, chapter:, completed_at: Time.current, source:)
    end

    def fresh_dashboard
      WorkDashboard.new(fiction: @fiction, user: @user)
    end

    def chapter_row_for(chapter)
      fresh_dashboard.chapter_rows.find { |row| row.chapter.id == chapter.id }
    end
  end
end
