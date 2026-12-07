# frozen_string_literal: true

require 'test_helper'

module AnnualAwards
  class GenreLeadersTest < ActiveSupport::TestCase
    include AnnualAwardsFixtureHelpers

    setup { park_fixture_rows! }

    test 'awards the leader when it clears the 20 percent gap and the 20-subscription minimum' do
      genre = genres(:one)
      leader = annual_fiction(genres: [genre])
      runner = annual_fiction(genres: [genre])
      pool(genre, size: 13)
      annual_subscriptions(leader, 30)
      annual_subscriptions(runner, 24)

      assert_equal([[genre.id, leader.id, 30, 24]], summary(call))
    end

    test 'gives no award when the lead is under 20 percent' do
      genre = genres(:one)
      leader = annual_fiction(genres: [genre])
      runner = annual_fiction(genres: [genre])
      pool(genre, size: 13)
      annual_subscriptions(leader, 30)
      annual_subscriptions(runner, 26)

      assert_empty call
    end

    test 'gives no award when the leader has fewer than 20 subscriptions' do
      genre = genres(:one)
      leader = annual_fiction(genres: [genre])
      runner = annual_fiction(genres: [genre])
      pool(genre, size: 13)
      annual_subscriptions(leader, 19)
      annual_subscriptions(runner, 1)

      assert_empty call
    end

    test 'the original genre is exempt from the 20-subscription minimum' do
      genre = genres(:original)
      leader = annual_fiction(genres: [genre])
      runner = annual_fiction(genres: [genre])
      pool(genre, size: 13)
      annual_subscriptions(leader, 12)
      annual_subscriptions(runner, 2)

      assert_equal([[genre.id, leader.id, 12, 2]], summary(call))
    end

    test 'a genre needs 15 fictions without 18+ to get an award' do
      genre = genres(:one)
      leader = annual_fiction(genres: [genre])
      adult_runner = annual_fiction(genres: [genre], content_rating: :eighteen)
      pool(genre, size: 13)
      annual_subscriptions(leader, 30)
      annual_subscriptions(adult_runner, 10)

      assert_empty call
    end

    test 'an 18+ leader can win, because the page blurs its cover' do
      genre = genres(:one)
      adult_leader = annual_fiction(genres: [genre], content_rating: :eighteen)
      runner = annual_fiction(genres: [genre])
      pool(genre, size: 14)
      annual_subscriptions(adult_leader, 30)
      annual_subscriptions(runner, 10)

      assert_equal([[genre.id, adult_leader.id, 30, 10]], summary(call))
    end

    test 'skips explicit-content genres' do
      genre = genres(:bl)
      leader = annual_fiction(genres: [genre])
      runner = annual_fiction(genres: [genre])
      pool(genre, size: 13)
      annual_subscriptions(leader, 30)
      annual_subscriptions(runner, 10)

      assert_empty call
    end

    test 'a fiction takes at most one genre award, and the genre with the bigger gap chooses first' do
      one = genres(:one)
      two = genres(:two)
      shared = annual_fiction(genres: [one, two])
      only_one = annual_fiction(genres: [one])
      only_two = annual_fiction(genres: [two])
      pool(one, size: 13)
      pool(two, size: 13)
      annual_subscriptions(shared, 30)
      annual_subscriptions(only_one, 10)
      annual_subscriptions(only_two, 20)

      assert_equal([[one.id, shared.id, 30, 10], [two.id, only_two.id, 20, nil]], summary(call))
    end

    private

    def pool(genre, size:)
      Array.new(size) { annual_fiction(genres: [genre]) }
    end

    def call
      GenreLeaders.new(period: Period.new(year: 2026)).call
    end

    def summary(awards)
      awards.map { |a| [a.genre.id, a.fiction.id, a.subscriptions, a.runner_up_subscriptions] }
    end
  end
end
