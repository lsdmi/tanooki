# frozen_string_literal: true

require 'test_helper'

class AnnualAwardsAdsenseTest < ActionDispatch::IntegrationTest
  include AnnualAwardsFixtureHelpers
  include Devise::Test::IntegrationHelpers

  setup do
    park_fixture_rows!
    travel_to kyiv(2027, 2, 1)
    annual_subscriptions(annual_fiction, 3)
  end

  test 'production renders the live adsense slot' do
    get_awards_in_production

    assert_select "#adsense-slot-annual_awards-2026 ins[data-ad-slot='#{Adsense::SLOTS[:annual_awards]}']", count: 1
  end

  test 'production hides the adsense slot from an ads-free reader' do
    reader = users(:user_one)
    reader.update!(ads_free_until: 1.month.from_now)
    sign_in reader

    get_awards_in_production

    assert_select '#adsense-slot-annual_awards-2026', count: 0
  end

  test 'an empty year has no adsense slot' do
    get_awards_in_production(2025)

    assert_select '#adsense-slot-annual_awards-2025', count: 0
  end

  private

  def get_awards_in_production(year = 2026)
    Rails.stub(:env, ActiveSupport::StringInquirer.new('production')) { get annual_awards_path(year:) }

    assert_response :ok
  end
end
