# frozen_string_literal: true

require 'test_helper'

class SiteAnnouncementTest < ActiveSupport::TestCase
  test 'a valid campaign is active inside its window' do
    row = build_announcement

    assert_predicate row, :valid?
    assert_predicate row, :active?
  end

  test 'ends_at must be after starts_at' do
    row = build_announcement(ends_at: 1.hour.ago)

    assert_not row.valid?
    assert_predicate row.errors[:ends_at], :any?
  end

  test 'cta_path must be a site path' do
    row = build_announcement(cta_path: 'https://example.com')

    assert_not row.valid?
    assert row.errors.of_kind?(:cta_path, :invalid)
  end

  test 'cta_path rejects protocol-relative urls' do
    row = build_announcement(cta_path: '//evil.example')

    assert_not row.valid?
    assert row.errors.of_kind?(:cta_path, :invalid)
  end

  test 'schedule_state is active inside the window' do
    assert_equal :active, build_announcement.schedule_state
  end

  test 'schedule_state is upcoming before starts_at' do
    row = build_announcement(starts_at: 1.day.from_now, ends_at: 2.days.from_now)

    assert_equal :upcoming, row.schedule_state
  end

  test 'schedule_state is past after ends_at' do
    row = build_announcement(starts_at: 2.days.ago, ends_at: 1.day.ago)

    assert_equal :past, row.schedule_state
  end

  test 'kind defaults to news' do
    assert_equal 'news', build_announcement.kind
  end

  test 'kind must be a known value' do
    row = build_announcement(kind: 'promo')

    assert_not row.valid?
    assert row.errors.of_kind?(:kind, :inclusion)
  end

  private

  def build_announcement(**attrs)
    SiteAnnouncement.new({
      slug: "camp-#{SecureRandom.hex(3)}", title: 'Новина', cta_label: 'Далі', cta_path: '/awards/2026',
      starts_at: 1.hour.ago, ends_at: 1.week.from_now, priority: 1, audience: 'everyone'
    }.merge(attrs))
  end
end
