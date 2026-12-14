# frozen_string_literal: true

require 'test_helper'

module Pokemons
  class WeeklyReportTest < ActiveSupport::TestCase
    setup do
      @as_of = Date.new(2026, 12, 14)
      @week_start = (@as_of - 6).in_time_zone.beginning_of_day
      @prior_start = (@as_of - 13).in_time_zone.beginning_of_day
      @user = users(:user_one)
      @other = users(:user_two)
      clear_activity_window
      TrainerProfile.find_by!(user_id: @user.id).update!(last_catch_at: @week_start + 1.day)
    end

    test 'counts players and reader overlap' do
      seed_current_reads
      snapshot = WeeklyReport.call(as_of: @as_of)

      assert_equal 1, snapshot.game_players
      assert_equal 2, snapshot.weekly_readers
      assert_equal 1, snapshot.readers_who_play
    end

    test 'reports chapter means for players and non-players' do
      seed_current_reads
      snapshot = WeeklyReport.call(as_of: @as_of)

      assert_in_delta 1.0, snapshot.chapters_players
      assert_in_delta 1.0, snapshot.chapters_non_players
    end

    test 'reports seven-day retention' do
      seed_current_reads
      seed_prior_activity
      snapshot = WeeklyReport.call(as_of: @as_of)

      assert_in_delta 100.0, snapshot.player_retention
      assert_in_delta 100.0, snapshot.reader_retention
    end

    test 'week label spans seven calendar days' do
      assert_equal '2026-12-08 … 2026-12-14', WeeklyReport.call(as_of: @as_of).week.label
    end

    test 'markdown includes the core rows' do
      markdown = WeeklyReport.new(as_of: @as_of).to_markdown

      assert_match(/Game players/, markdown)
      assert_match(/Readers who also played/, markdown)
      assert_match(/7-day retention/, markdown)
    end

    private

    def clear_activity_window
      TrainerProfile.update_all(
        last_catch_at: nil, last_training_at: nil, last_studio_visit_at: nil, last_battle_at: nil
      )
      range = @prior_start..@as_of.in_time_zone.end_of_day
      ReadingChapterRead.where(completed_at: range).delete_all
      PokemonBattle.where(created_at: range).delete_all
    end

    def seed_current_reads
      chapter = chapters(:one)
      create_read(@user, chapter, @week_start + 2.days)
      create_read(@other, chapter, @week_start + 2.days)
    end

    def seed_prior_activity
      TrainerProfile.find_by!(user_id: @user.id).update!(last_training_at: @prior_start + 1.day)
      create_read(@other, chapters(:two), @prior_start + 1.day)
    end

    def create_read(user, chapter, completed_at)
      ReadingChapterRead.create!(user:, fiction: chapter.fiction, chapter:, completed_at:, source: 'scroll')
    end
  end
end
