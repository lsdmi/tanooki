# frozen_string_literal: true

require 'test_helper'

module SiteAnnouncements
  class CurrentTest < ActiveSupport::TestCase
    setup do
      SiteAnnouncement.delete_all
      @user = users(:user_two)
      @high = create_row(slug: 'high', priority: 10)
      @low = create_row(slug: 'low', priority: 1)
    end

    test 'returns the highest priority active campaign' do
      assert_equal @high, Current.call(user: nil)
    end

    test 'signed_in audience is hidden from guests' do
      SiteAnnouncement.delete_all
      create_row(slug: 'studio-covers', priority: 5, audience: 'signed_in')

      assert_nil Current.call(user: nil)
      assert_equal 'studio-covers', Current.call(user: @user).slug
    end

    private

    def create_row(slug:, priority:, audience: 'everyone')
      SiteAnnouncement.create!(
        slug:, title: slug, cta_label: 'Ок', cta_path: '/awards/2026',
        starts_at: 1.hour.ago, ends_at: 1.week.from_now, priority:, audience:
      )
    end
  end
end
