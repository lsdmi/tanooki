# frozen_string_literal: true

require 'test_helper'

module Admin
  class SiteAnnouncementsControllerTest < ActionDispatch::IntegrationTest
    include Devise::Test::IntegrationHelpers

    setup do
      @admin = users(:user_one)
      @member = users(:user_two)
      SiteAnnouncement.delete_all
      @row = SiteAnnouncement.create!(
        slug: 'admin-row', title: 'Тест', cta_label: 'Далі', cta_path: '/awards/2026',
        starts_at: 1.hour.ago, ends_at: 1.week.from_now, priority: 1, audience: 'everyone'
      )
    end

    test 'an admin opens the list' do
      sign_in @admin

      get admin_site_announcements_url

      assert_response :success
      assert_select 'h2', text: 'Тест'
    end

    test 'a member cannot open the list' do
      sign_in @member

      get admin_site_announcements_url

      assert_redirected_to root_path
    end

    test 'an admin creates a campaign' do
      sign_in @admin

      assert_difference -> { SiteAnnouncement.count }, 1 do
        post admin_site_announcements_url, params: {
          site_announcement: {
            slug: 'new-camp', title: 'Нова', body: '', cta_label: 'Йдемо', cta_path: '/fictions',
            starts_at: 1.hour.ago, ends_at: 3.days.from_now, priority: 2, audience: 'everyone'
          }
        }
      end
      assert_redirected_to admin_site_announcements_path
    end
  end
end
