# frozen_string_literal: true

require 'test_helper'

module AnnualAwards
  class PagePresenterTest < ActiveSupport::TestCase
    include AnnualAwardsFixtureHelpers

    setup { park_fixture_rows! }

    test 'blurs 18+ rows only for viewers who have not acknowledged adult content' do
      fiction = annual_fiction(created_at: kyiv(2026, 2, 1), content_rating: :eighteen)
      annual_subscriptions(fiction, 3)
      summary = awards_summary

      assert PagePresenter.new(summary, blur_adult: true).fiction_rows.first.blur
      assert_not PagePresenter.new(summary, blur_adult: false).fiction_rows.first.blur
    end

    test 'leaves out zero stats and labels the rest with the Ukrainian plural' do
      fiction = annual_fiction(created_at: kyiv(2025, 1, 1))
      moment = kyiv(2026, 5, 1)
      annual_chapter(fiction, created_at: moment, published_at: moment)

      stats = PagePresenter.new(awards_summary, blur_adult: false).stats

      pairs = stats.map { |stat| [stat.count, stat.label] }

      assert_equal [[1, 'розділ']], pairs
    end

    test 'a year with no data is empty' do
      summary = Payload.build(Report.new(year: 2025, now: kyiv(2027, 2, 1)).call)

      assert_predicate PagePresenter.new(summary, blur_adult: false), :empty?
    end

    private

    def awards_summary
      Payload.build(Report.new(year: 2026, now: kyiv(2027, 2, 1)).call)
    end
  end
end
