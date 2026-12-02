# frozen_string_literal: true

require 'test_helper'

module Notifications
  class DetectNewChaptersJobTest < ActiveJob::TestCase
    include NotificationReadersHelper

    setup do
      @fiction = fictions(:one)
      @chapter = chapters(:one)
      @reader = create_reader('a')
      # Only the chapter under test is pending; fixture chapters are stamped so they cannot add notifications.
      Chapter.where.not(id: @chapter.id).update_all(notified_at: Time.current)
      ReadingProgress.create!(user: @reader, fiction: @fiction, chapter: @chapter)
    end

    test 'announces a live chapter once and a second run adds nothing' do
      DetectNewChaptersJob.perform_now
      DetectNewChaptersJob.perform_now

      assert_equal 1, Notification.where(chapter: @chapter).count
    end

    test 'a draft is announced once it is published' do
      @chapter.update_column(:status, 'draft')
      DetectNewChaptersJob.perform_now

      assert_empty Notification.where(chapter: @chapter)

      @chapter.update_column(:status, 'published')
      DetectNewChaptersJob.perform_now

      assert_equal 1, Notification.where(chapter: @chapter).count
    end

    test 'a scheduled chapter is announced when its time comes, not before' do
      @chapter.update_column(:published_at, 1.hour.from_now)
      DetectNewChaptersJob.perform_now

      assert_empty Notification.where(chapter: @chapter)

      travel 2.hours do
        DetectNewChaptersJob.perform_now
      end

      assert_equal 1, Notification.where(chapter: @chapter).count
    end

    test 'republishing with a new published_at does not notify again' do
      DetectNewChaptersJob.perform_now
      @chapter.update_column(:published_at, 1.day.from_now)
      DetectNewChaptersJob.perform_now
      @chapter.update_column(:published_at, Time.current)
      DetectNewChaptersJob.perform_now

      assert_equal 1, Notification.where(chapter: @chapter).count
    end

    test 'a chapter of a deleted fiction is not announced' do
      @fiction.update_column(:deleted_at, Time.current)

      DetectNewChaptersJob.perform_now

      assert_empty Notification.where(chapter: @chapter)
    end

    test 'one failing chapter does not stop the others, and the run is reported as failed' do
      other = chapters(:two)
      other.update_column(:notified_at, nil)
      real_call = ChapterFanout.method(:call)
      failing = lambda do |chapter|
        raise 'boom' if chapter.id == @chapter.id

        real_call.call(chapter)
      end

      ChapterFanout.stub(:call, failing) do
        assert_raises(ApplicationJob::BatchErrors) { DetectNewChaptersJob.perform_now }
      end

      assert_empty Notification.where(chapter: @chapter)
      assert_equal 1, Notification.where(chapter: other).count
    end
  end
end
