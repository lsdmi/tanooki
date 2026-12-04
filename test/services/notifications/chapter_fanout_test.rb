# frozen_string_literal: true

require 'test_helper'

module Notifications
  class ChapterFanoutTest < ActiveSupport::TestCase
    include NotificationReadersHelper

    setup do
      @fiction = fictions(:one)
      @chapter = chapters(:one)
    end

    test 'creates one notification per eligible reader' do
      first = create_reader('a')
      second = create_reader('b')
      reader_of!(first)
      reader_of!(second)

      ChapterFanout.call(@chapter)

      assert_equal [first.id, second.id].sort, Notification.where(chapter: @chapter).pluck(:user_id).sort
    end

    test 'each notification carries the chapter fiction, kind and source' do
      reader_of!(create_reader('a'))

      ChapterFanout.call(@chapter)

      notification = Notification.find_by(chapter: @chapter)

      assert_equal [@fiction.id, 'new_chapter', 'reading'],
                   [notification.fiction_id, notification.kind, notification.source]
    end

    test 'stamps the chapter when it is announced' do
      reader_of!(create_reader('a'))

      ChapterFanout.call(@chapter)

      assert_predicate Chapter.find(@chapter.id).notified_at, :present?
    end

    test 'a second run adds nothing' do
      reader_of!(create_reader('a'))
      ChapterFanout.call(@chapter)

      assert_no_difference -> { Notification.count } do
        ChapterFanout.call(@chapter)
      end
    end

    test 'a chapter hidden by a licence takedown is stamped but not announced' do
      reader_of!(create_reader('a'))

      @chapter.stub(:license_hidden?, true) { ChapterFanout.call(@chapter) }

      assert_empty Notification.where(chapter: @chapter)
      assert_predicate Chapter.find(@chapter.id).notified_at, :present?
    end

    test 'a chapter deleted before fan-out is not announced and stays unstamped' do
      reader_of!(create_reader('a'))
      @chapter.destroy

      ChapterFanout.call(@chapter)

      assert_empty Notification.where(chapter: @chapter)
      assert_nil Chapter.unscoped.find(@chapter.id).notified_at
    end

    test 'a draft is not announced and stays unstamped' do
      reader_of!(create_reader('a'))
      @chapter.update_column(:status, 'draft')

      ChapterFanout.call(@chapter)

      assert_empty Notification.where(chapter: @chapter)
      assert_nil Chapter.find(@chapter.id).notified_at
    end

    test 'a chapter without readers is stamped and creates nothing' do
      ChapterFanout.call(@chapter)

      assert_empty Notification.where(chapter: @chapter)
      assert_predicate Chapter.find(@chapter.id).notified_at, :present?
    end

    test 'an 18+ chapter is not announced to a reader who has not confirmed their age' do
      reader = create_reader('a')
      adult_chapter_read_by!(reader)

      ChapterFanout.call(@chapter)

      assert_empty Notification.where(chapter: @chapter)
    end

    test 'an 18+ chapter is announced to a reader who confirmed their age' do
      reader = create_reader('a')
      reader.update_column(:adult_content_acknowledged_at, Date.current)
      adult_chapter_read_by!(reader)

      ChapterFanout.call(@chapter)

      assert_equal [reader.id], Notification.where(chapter: @chapter).pluck(:user_id)
    end

    private

    def reader_of!(user)
      ReadingProgress.create!(user:, fiction: @fiction, chapter: @chapter)
    end

    def adult_chapter_read_by!(user)
      adult = fictions(:eighteen)
      @chapter.update_column(:fiction_id, adult.id)
      ReadingProgress.create!(user:, fiction: adult, chapter: @chapter)
    end
  end
end
