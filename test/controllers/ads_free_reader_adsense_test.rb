# frozen_string_literal: true

require 'test_helper'

class AdsFreeReaderAdsenseTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @reader = users(:user_two)
    @reader.update!(buymeacoffee_tier: nil, ads_free_until: nil)
    @chapter = chapters(:one)
  end

  test 'production reader omits in-chapter slots for a perk holder' do
    sign_in_pass_holder
    with_production_adsense { get chapter_url(@chapter) }

    assert_select '.reader-ad-slot', count: 0
  end

  test 'production reader omits the ad drawer for a perk holder' do
    sign_in_pass_holder
    with_production_adsense { get chapter_url(@chapter) }

    assert_select '[data-controller="reader-ad-drawer"]', count: 0
  end

  test 'production still serves the top reader slot for an ordinary reader' do
    sign_in @reader
    with_production_adsense { get chapter_url(@chapter) }

    assert_select "#adsense-slot-chapter_reader_top-#{@chapter.id}.reader-ad-slot", count: 1
  end

  test 'production still serves the reader ad drawer for an ordinary reader' do
    sign_in @reader
    with_production_adsense { get chapter_url(@chapter) }

    assert_select '[data-controller="reader-ad-drawer"]', count: 1
  end

  test 'development preview omits slots for a perk holder' do
    sign_in_supporter
    visit_home_in_development

    assert_select 'section.home-banners', count: 0
  end

  test 'development preview skips the adblock check for a perk holder' do
    sign_in_supporter
    visit_home_in_development

    assert_select 'body[data-adblock-check="false"]'
  end

  private

  def with_production_adsense(&)
    Rails.stub(:env, ActiveSupport::StringInquirer.new('production'), &)
  end

  def sign_in_pass_holder
    @reader.update!(ads_free_until: 1.month.from_now)
    sign_in @reader
  end

  def sign_in_supporter
    @reader.update!(buymeacoffee_tier: 'supporter')
    sign_in @reader
  end

  def visit_home_in_development
    Rails.stub(:env, ActiveSupport::StringInquirer.new('development')) do
      Search::TagCounts.stub(:call, {}) { get root_url }
    end
  end
end
