# frozen_string_literal: true

require 'test_helper'

class SiteAnnouncementDismissalsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    SiteAnnouncement.delete_all
    @row = SiteAnnouncement.create!(
      slug: 'dismiss-me', title: 'Новина', cta_label: 'Далі', cta_path: '/awards/2026',
      starts_at: 1.hour.ago, ends_at: 1.week.from_now, priority: 1, audience: 'everyone'
    )
  end

  test 'a guest dismiss hides the strip on the next home visit' do
    post site_announcement_dismissal_url(@row)
    follow_redirect!
    get root_url

    assert_response :success
    assert_select 'aside', text: /Новина/, count: 0
  end

  test 'a member dismiss creates a dismissal row' do
    user = users(:user_two)
    sign_in user

    assert_difference -> { SiteAnnouncementDismissal.where(user:).count }, 1 do
      post site_announcement_dismissal_url(@row)
    end
    assert_redirected_to root_path
  end
end
