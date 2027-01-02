# frozen_string_literal: true

require 'test_helper'

class AnnualAwardsControllerTest < ActionDispatch::IntegrationTest
  include AnnualAwardsFixtureHelpers
  include Devise::Test::IntegrationHelpers

  setup { park_fixture_rows! }

  test 'an open year answers 404' do
    travel_to kyiv(2026, 12, 7) do
      get '/awards/2026'
    end

    assert_response :not_found
  end

  test 'a future year answers 404' do
    travel_to kyiv(2026, 12, 7) do
      get '/awards/2027'
    end

    assert_response :not_found
  end

  test 'a closed year renders its title and heading' do
    seed_closed_year
    travel_to kyiv(2027, 2, 1) do
      get '/awards/2026'
    end

    assert_response :ok

    assert_select 'title', 'Підсумки 2026 року | Бака'
    assert_select 'h1', 'Підсумки 2026'
  end

  test 'a closed year links its canonical URL and renders the award sections' do
    seed_closed_year
    travel_to kyiv(2027, 2, 1) do
      get '/awards/2026'
    end

    assert_select 'link[rel=canonical][href=?]', 'http://www.example.com/awards/2026'

    assert_select 'h2', text: 'Твір року'
  end

  test 'a section with no rows is not rendered, and a year with no data shows only the empty message' do
    travel_to kyiv(2027, 2, 1) do
      get '/awards/2025'
    end

    assert_response :ok

    assert_select 'section h2', count: 0

    assert_select 'p', text: 'За 2025 рік ще немає підсумків.'
  end

  test 'links to other closed years under previous awards' do
    travel_to kyiv(2027, 2, 1) do
      get '/awards/2026'
    end

    assert_select 'nav[aria-label="Попередні підсумки"]' do
      assert_select 'a[href=?]', '/awards/2025', text: 'Підсумки 2025'
      assert_select 'a[href=?]', '/awards/2026', count: 0
    end
  end

  test 'guests see 18+ covers blurred, and a viewer who acknowledged 18+ sees them clear' do
    seed_adult_closed_year
    travel_to kyiv(2027, 2, 1) do
      get '/awards/2026'
    end

    assert_select 'img.blur-md', minimum: 1

    user = users(:user_one)
    user.update!(adult_content_acknowledged_at: Date.current)
    sign_in user
    travel_to kyiv(2027, 2, 1) do
      get '/awards/2026'
    end

    assert_select 'img.blur-md', count: 0
  end

  private

  # One fiction with a team, a cover, and subscriptions in 2026, so the team and fiction sections have rows.
  def seed_closed_year
    team = annual_scanlator
    fiction = annual_fiction(created_at: kyiv(2026, 2, 1))
    attach_annual_cover(fiction)
    moment = kyiv(2026, 5, 1)
    annual_chapter(fiction, created_at: moment, published_at: moment, scanlators: [team])
    annual_subscriptions(fiction, 3)
  end

  def seed_adult_closed_year
    fiction = annual_fiction(created_at: kyiv(2026, 2, 1), content_rating: :eighteen)
    attach_annual_cover(fiction)
    annual_subscriptions(fiction, 3)
  end
end
