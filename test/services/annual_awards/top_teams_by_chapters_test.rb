# frozen_string_literal: true

require 'test_helper'

module AnnualAwards
  class TopTeamsByChaptersTest < ActiveSupport::TestCase
    include AnnualAwardsFixtureHelpers

    setup { park_fixture_rows! }

    test 'counts distinct chapters per team, and a joint chapter counts for each team' do
      alpha = annual_scanlator
      beta = annual_scanlator
      fiction = annual_fiction
      inside = kyiv(2026, 5, 1)
      annual_chapter(fiction, created_at: inside, published_at: inside, scanlators: [alpha, beta])
      annual_chapter(fiction, created_at: inside, published_at: inside, scanlators: [alpha])

      entries = call

      assert_equal([[alpha.id, 2], [beta.id, 1]], entries.map { |e| [e.scanlator.id, e.chapters_count] })
    end

    test 'ignores chapters outside the year, drafts, and chapters of hidden fictions' do
      team = annual_scanlator
      visible = annual_fiction
      hidden = annual_fiction(hidden: true)
      annual_chapter(visible, created_at: kyiv(2025, 6, 1), published_at: kyiv(2025, 6, 1), scanlators: [team])
      annual_chapter(visible, created_at: kyiv(2026, 5, 1), published_at: kyiv(2026, 5, 1), status: 'draft',
                              scanlators: [team])
      annual_chapter(hidden, created_at: kyiv(2026, 5, 1), published_at: kyiv(2026, 5, 1), scanlators: [team])

      assert_empty call
    end

    test 'counts chapters of 18+ fictions, which the page blurs' do
      team = annual_scanlator
      adult = annual_fiction(content_rating: :eighteen)
      annual_chapter(adult, created_at: kyiv(2026, 5, 1), published_at: kyiv(2026, 5, 1), scanlators: [team])

      assert_equal 1, call.first.chapters_count
    end

    test 'breaks ties in favour of the lower team id' do
      first = annual_scanlator
      second = annual_scanlator
      fiction = annual_fiction
      moment = kyiv(2026, 5, 1)
      annual_chapter(fiction, created_at: moment, published_at: moment, scanlators: [second])
      annual_chapter(fiction, created_at: moment, published_at: moment, scanlators: [first])

      assert_equal([first.id, second.id], call.map { |e| e.scanlator.id })
    end

    test 'orders by chapter count and cuts to the limit' do
      alpha = annual_scanlator
      beta = annual_scanlator
      fiction = annual_fiction
      2.times do
        annual_chapter(fiction, created_at: kyiv(2026, 5, 1), published_at: kyiv(2026, 5, 1), scanlators: [beta])
      end
      annual_chapter(fiction, created_at: kyiv(2026, 5, 1), published_at: kyiv(2026, 5, 1), scanlators: [alpha])

      top = call(limit: 1)

      assert_equal([beta.id], top.map { |e| e.scanlator.id })
    end

    private

    def call(limit: TopTeamsByChapters::LIMIT)
      TopTeamsByChapters.new(period: Period.new(year: 2026), now: kyiv(2026, 12, 7), limit:).call
    end
  end
end
