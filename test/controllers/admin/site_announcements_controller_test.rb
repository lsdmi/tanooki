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
      assert_select 'span', text: 'Зараз'
    end

    test 'list is ordered by starts_at ascending' do
      sign_in @admin
      later = SiteAnnouncement.create!(
        slug: 'later-camp', title: 'Пізніше', cta_label: 'Далі', cta_path: '/fictions',
        starts_at: 2.weeks.from_now, ends_at: 3.weeks.from_now, priority: 99, audience: 'everyone'
      )
      earlier = SiteAnnouncement.create!(
        slug: 'earlier-camp', title: 'Раніше', cta_label: 'Далі', cta_path: '/fictions',
        starts_at: 2.weeks.ago, ends_at: 1.week.ago, priority: 0, audience: 'everyone'
      )

      get admin_site_announcements_url

      assert_response :success

      titles = css_select('h2').map(&:text)

      assert_equal [earlier.title, @row.title, later.title], titles
    end

    test 'list badges mark past active and upcoming' do
      sign_in @admin
      SiteAnnouncement.create!(
        slug: 'later-camp', title: 'Пізніше', cta_label: 'Далі', cta_path: '/fictions',
        starts_at: 2.weeks.from_now, ends_at: 3.weeks.from_now, priority: 99, audience: 'everyone'
      )
      SiteAnnouncement.create!(
        slug: 'earlier-camp', title: 'Раніше', cta_label: 'Далі', cta_path: '/fictions',
        starts_at: 2.weeks.ago, ends_at: 1.week.ago, priority: 0, audience: 'everyone'
      )

      get admin_site_announcements_url

      assert_response :success
      assert(%w[Минула Зараз Запланована].all? { |label| response.body.include?(label) })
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
            starts_at: 1.hour.ago, ends_at: 3.days.from_now, priority: 2, audience: 'everyone', kind: 'hit'
          }
        }
      end
      assert_redirected_to admin_site_announcements_path
      assert_equal 'hit', SiteAnnouncement.find_by!(slug: 'new-camp').kind
    end
  end
end
