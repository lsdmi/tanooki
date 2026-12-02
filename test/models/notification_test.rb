# frozen_string_literal: true

require 'test_helper'

class NotificationTest < ActiveSupport::TestCase
  setup do
    @user = users(:user_two)
    @fiction = fictions(:one)
    @chapter = chapters(:one)
  end

  test 'is valid for a reader, a chapter of the same fiction and a kind' do
    assert_predicate build_notification, :valid?
  end

  test 'rejects a fiction that is not the chapter fiction' do
    notification = build_notification(fiction: fictions(:two))

    assert_not notification.valid?
    assert_includes notification.errors[:fiction], 'must be the fiction of the chapter'
  end

  test 'allows one notification per reader, chapter and kind' do
    build_notification.save!
    duplicate = build_notification

    assert_not duplicate.valid?
    assert duplicate.errors.of_kind?(:chapter_id, :taken)
  end

  test 'the database rejects a duplicate so a repeated fan-out cannot double-notify' do
    build_notification.save!

    assert_raises(ActiveRecord::RecordNotUnique) do
      Notification.insert_all!([{ user_id: @user.id, fiction_id: @fiction.id, chapter_id: @chapter.id,
                                  kind: 0, source: 0, created_at: Time.current }])
    end
  end

  test 'unread excludes read notifications' do
    unread = build_notification.tap(&:save!)
    read = build_notification(chapter: chapters(:two), read_at: Time.current).tap(&:save!)

    assert_includes Notification.unread, unread
    assert_not_includes Notification.unread, read
  end

  test 'destroying a chapter removes its notifications' do
    notification = build_notification.tap(&:save!)

    chapters(:one).really_destroy!

    assert_not Notification.exists?(notification.id)
  end

  private

  def build_notification(**attrs)
    Notification.new({ user: @user, fiction: @fiction, chapter: @chapter, kind: :new_chapter, source: :reading }
      .merge(attrs))
  end
end
