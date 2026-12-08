# frozen_string_literal: true

require 'test_helper'

module AnnualAwards
  class TotalsTest < ActiveSupport::TestCase
    include AnnualAwardsFixtureHelpers

    setup do
      park_fixture_rows!
      Comment.update_all(created_at: kyiv(2020, 1, 1))
      User.update_all(created_at: kyiv(2020, 1, 1))
    end

    test 'counts chapters, new fictions, teams, reads, thanks, reviews, comments, and new users' do
      visible = annual_fiction(created_at: kyiv(2026, 2, 1))
      annual_fiction(created_at: kyiv(2026, 3, 1), content_rating: :eighteen)
      hidden = annual_fiction(created_at: kyiv(2026, 3, 1), hidden: true)
      team = annual_scanlator
      moment = kyiv(2026, 5, 1)

      first = annual_chapter(visible, created_at: moment, published_at: moment, scanlators: [team])
      second = annual_chapter(visible, created_at: moment, published_at: moment, scanlators: [team])
      hidden_chapter = annual_chapter(hidden, created_at: moment, published_at: moment, scanlators: [annual_scanlator])
      first.update_column(:views, 15)
      second.update_column(:views, 25)
      hidden_chapter.update_column(:views, 99)

      new_readers = annual_user_ids(2)
      User.where(id: new_readers).update_all(created_at: moment)

      annual_thank(first, user: users(:user_one), created_at: moment)
      annual_thank(second, user: users(:user_two), created_at: moment)
      annual_thank(second, user: users(:user_one), created_at: kyiv(2025, 6, 1))
      annual_review(visible, created_at: moment)

      totals = Totals.new(period: Period.new(year: 2026), now: kyiv(2026, 12, 7)).call

      expected = {
        chapters_count: 2, new_fictions_count: 2, active_teams_count: 1, reads_count: 40,
        thanks_count: 2, reviews_count: 1, comments_count: 0, new_users_count: 2
      }

      assert_equal expected, totals.to_h
    end
  end
end
