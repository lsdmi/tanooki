# frozen_string_literal: true

require 'test_helper'

class FictionListingScopesTest < ActiveSupport::TestCase
  setup do
    @fiction = fictions(:one)
    @other = fictions(:two)
    @fiction.scanlator_ids = @fiction.scanlators.ids
    @other.scanlator_ids = @other.scanlators.ids
  end

  test 'finished is completed_at present' do
    @fiction.update!(completed_at: Time.current)

    assert_includes Fiction.finished, @fiction
    assert_not_includes Fiction.finished, @other
  end

  test 'live is recent last_chapter_at without complete' do
    @fiction.update!(chapter_count: 3, last_chapter_at: 1.day.ago, completed_at: nil)

    assert_includes Fiction.live, @fiction
    assert_not_includes Fiction.live, @other
  end

  test 'announced is a listing with no public chapter time' do
    @fiction.update!(chapter_count: 4, last_chapter_at: nil, completed_at: nil)

    assert_includes Fiction.announced, @fiction
    assert_not_includes Fiction.stale, @fiction
    assert_not_includes Fiction.live, @fiction
  end

  test 'a pause stays out of live and stale' do
    @fiction.update!(chapter_count: 3, last_chapter_at: 1.day.ago, paused_at: Time.current)

    assert_not_includes Fiction.live, @fiction
    assert_not_includes Fiction.stale, @fiction
  end

  test 'a pause stays out of announced and finished' do
    @fiction.update!(chapter_count: 3, last_chapter_at: 91.days.ago, paused_at: Time.current)

    assert_not_includes Fiction.announced, @fiction
    assert_not_includes Fiction.finished, @fiction
  end

  test 'stale is old last_chapter_at without complete' do
    @fiction.update!(chapter_count: 3, last_chapter_at: 91.days.ago, completed_at: nil)

    assert_includes Fiction.stale, @fiction
    assert_not_includes Fiction.live, @fiction
    assert_not_includes Fiction.finished, @fiction
  end

  test 'fresh_for_promo keeps finished and live, drops stale' do
    @fiction.update!(chapter_count: 3, last_chapter_at: 1.day.ago, completed_at: nil, paused_at: nil)
    @other.update!(
      chapter_count: 5, last_chapter_at: 200.days.ago, completed_at: Time.current, paused_at: nil
    )
    stale = fictions(:eighteen)
    stale.update_columns(
      chapter_count: 3, last_chapter_at: 91.days.ago, completed_at: nil, paused_at: nil
    )

    assert_includes Fiction.fresh_for_promo, @fiction
    assert_includes Fiction.fresh_for_promo, @other
    assert_not_includes Fiction.fresh_for_promo, stale
  end

  test 'fresh_for_promo drops paused works' do
    @fiction.update!(chapter_count: 3, last_chapter_at: 1.day.ago, paused_at: Time.current, completed_at: nil)

    assert_not_includes Fiction.fresh_for_promo, @fiction
  end

  test 'digest_window includes the start and excludes the end of the range' do
    range = Time.zone.parse('2026-09-15 14:00')...Time.zone.parse('2026-09-17 14:00')

    @fiction.update!(created_at: Time.zone.parse('2026-09-15 14:00'))
    @other.update!(created_at: Time.zone.parse('2026-09-17 14:00'))

    assert_includes Fiction.digest_window(range), @fiction
    assert_not_includes Fiction.digest_window(range), @other
  end

  test 'digest_window lists newest first' do
    range = Time.zone.parse('2026-09-14 00:00')...Time.zone.parse('2026-09-17 00:00')

    @fiction.update!(created_at: Time.zone.parse('2026-09-14 12:00'))
    @other.update!(created_at: Time.zone.parse('2026-09-16 12:00'))

    assert_equal [@other.id, @fiction.id],
                 Fiction.digest_window(range).where(id: [@fiction.id, @other.id]).map(&:id)
  end
end
