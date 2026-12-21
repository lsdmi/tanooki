# frozen_string_literal: true

require 'test_helper'

module Admin
  class ShowcasesControllerTest < ActionDispatch::IntegrationTest
    include Devise::Test::IntegrationHelpers

    setup do
      @admin = users(:user_one)
      @member = users(:user_two)
      @fiction = fictions(:one)
      @fiction.lettering.purge
    end

    test 'an admin opens the showcase kit screen' do
      sign_in @admin

      get admin_showcase_url

      assert_response :success
      assert_select 'h1', text: 'Вітрина сезону'
      assert_select 'input[name="showcase[slots][][slug]"]', count: 5
    end

    test 'a member cannot open the showcase kit' do
      sign_in @member

      get admin_showcase_url

      assert_redirected_to root_path
    end

    test 'a member cannot save the showcase kit' do
      sign_in @member

      patch admin_showcase_url, params: { showcase: { name: 'Q1 2027', slots: [{ slug: @fiction.slug }] } }

      assert_redirected_to root_path
      assert_nil ShowcaseSeason.current_season
    end

    test 'an admin saves a season kit' do
      sign_in @admin

      patch admin_showcase_url, params: kit_params(
        banner: showcase_banner_upload,
        lettering: showcase_lettering_upload
      )

      assert_redirected_to admin_showcase_path
      assert_equal 'Q1 2027', ShowcaseSeason.current_season.name
      assert_predicate @fiction.reload, :showcase_kit_ready?
    end

    test 'an incomplete kit is not ready' do
      sign_in @admin
      @fiction.banner.purge
      @fiction.lettering.purge

      patch admin_showcase_url, params: kit_params(banner: showcase_banner_upload)

      assert_redirected_to admin_showcase_path
      assert_not @fiction.reload.showcase_kit_ready?
    end

    test 'the admin screen marks an incomplete kit' do
      sign_in @admin
      @fiction.lettering.purge
      save_slot

      get admin_showcase_url

      assert_select 'span', text: 'Комплект неповний'
    end

    test 'saving a kit changes the guest fictions etag' do
      get fictions_path
      before = response.headers['ETag']

      sign_in @admin
      patch admin_showcase_url, params: kit_params(
        banner: showcase_banner_upload,
        lettering: showcase_lettering_upload
      )
      sign_out @admin
      get fictions_path

      assert_not_equal before, response.headers['ETag']
    end

    test 'a legacy 3:1 banner is rejected' do
      sign_in @admin

      patch admin_showcase_url, params: kit_params(banner: legacy_banner_upload)

      assert_response :unprocessable_content
      assert_nil ShowcaseSeason.current_season
    end

    private

    def kit_params(banner: nil, lettering: nil)
      slot = { slug: @fiction.slug }
      slot[:banner] = banner if banner
      slot[:lettering] = lettering if lettering
      { showcase: { name: 'Q1 2027', slots: [slot] } }
    end

    def save_slot
      patch admin_showcase_url, params: kit_params
    end
  end
end
