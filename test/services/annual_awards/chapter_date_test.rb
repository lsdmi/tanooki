# frozen_string_literal: true

require 'test_helper'

module AnnualAwards
  class ChapterDateTest < ActiveSupport::TestCase
    include AnnualAwardsFixtureHelpers

    setup { park_fixture_rows! }

    test 'counts a chapter by its publish time, even when it was created in an earlier year' do
      fiction = annual_fiction
      late = annual_chapter(fiction, created_at: kyiv(2025, 12, 20), published_at: kyiv(2026, 2, 1))

      assert_equal [late.id], published_ids(now: kyiv(2026, 12, 7))
    end

    test 'falls back to the creation time when the chapter has no publish time' do
      fiction = annual_fiction
      undated = annual_chapter(fiction, created_at: kyiv(2026, 7, 1), published_at: nil)

      assert_equal [undated.id], published_ids(now: kyiv(2026, 12, 7))
    end

    test 'skips chapters outside the year on both sides' do
      fiction = annual_fiction
      annual_chapter(fiction, created_at: kyiv(2025, 12, 31, 23, 59), published_at: kyiv(2025, 12, 31, 23, 59))
      inside = annual_chapter(fiction, created_at: kyiv(2026, 6, 1), published_at: kyiv(2026, 6, 1))

      assert_equal [inside.id], published_ids(now: kyiv(2027, 6, 1))
    end

    test 'excludes the first moment of the next year' do
      fiction = annual_fiction
      annual_chapter(fiction, created_at: kyiv(2027, 1, 1), published_at: kyiv(2027, 1, 1))

      assert_empty published_ids(now: kyiv(2027, 2, 1))
    end

    test 'excludes chapters scheduled after now' do
      fiction = annual_fiction
      annual_chapter(fiction, created_at: kyiv(2026, 11, 1), published_at: kyiv(2026, 12, 20))

      assert_empty published_ids(now: kyiv(2026, 12, 7))
    end

    test 'excludes drafts and soft-deleted chapters' do
      fiction = annual_fiction
      annual_chapter(fiction, created_at: kyiv(2026, 6, 1), published_at: kyiv(2026, 6, 1), status: 'draft')
      deleted = annual_chapter(fiction, created_at: kyiv(2026, 6, 1), published_at: kyiv(2026, 6, 1))
      deleted.update_column(:deleted_at, Time.current)

      assert_empty published_ids(now: kyiv(2026, 12, 7))
    end

    private

    def published_ids(now:)
      ChapterDate.published_in(Period.new(year: 2026), now:).pluck(:id)
    end
  end
end
