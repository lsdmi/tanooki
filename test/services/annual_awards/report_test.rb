# frozen_string_literal: true

require 'test_helper'

module AnnualAwards
  class ReportTest < ActiveSupport::TestCase
    include AnnualAwardsFixtureHelpers

    setup { park_fixture_rows! }

    test 'assembles the year page from the same rules as its parts' do
      team = annual_scanlator
      fiction = annual_fiction(created_at: kyiv(2026, 2, 1))
      moment = kyiv(2026, 5, 1)
      annual_chapter(fiction, created_at: moment, published_at: moment, scanlators: [team])
      annual_subscriptions(fiction, 3)

      report = Report.new(year: 2026, now: kyiv(2026, 12, 7)).call

      assert_equal(
        { closed: false, chapters: 1, new_fictions: 1, teams: [team.id], fictions: [fiction.id], genre_awards: [] },
        { closed: report.closed, chapters: report.totals.chapters_count, new_fictions: report.new_fictions.count,
          teams: report.team_leaders.map { |entry| entry.scanlator.id },
          fictions: report.fiction_leaders.map { |entry| entry.fiction.id }, genre_awards: report.genre_awards }
      )
    end

    test 'a finished year is closed' do
      report = Report.new(year: 2025, now: kyiv(2026, 12, 7)).call

      assert report.closed
    end

    test 'a year without activity has empty sections' do
      report = Report.new(year: 2025, now: kyiv(2026, 12, 7)).call

      assert_equal(
        { chapters: 0, teams: [], fictions: [], genre_awards: [] },
        { chapters: report.totals.chapters_count, teams: report.team_leaders,
          fictions: report.fiction_leaders, genre_awards: report.genre_awards }
      )
    end
  end
end
