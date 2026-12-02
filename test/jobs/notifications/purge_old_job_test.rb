# frozen_string_literal: true

require 'test_helper'

module Notifications
  class PurgeOldJobTest < ActiveJob::TestCase
    setup do
      @user = users(:user_two)
      @fiction = fictions(:one)
    end

    test 'deletes notifications older than the retention and keeps the rest' do
      freeze_time
      expired = create_notification(chapters(:one), created_at: Notification::RETENTION.ago - 1.second)
      kept = create_notification(chapters(:two), created_at: Notification::RETENTION.ago + 1.second)

      PurgeOldJob.perform_now

      assert_not Notification.exists?(expired.id)
      assert_predicate Notification.where(id: kept.id), :exists?
    end

    private

    def create_notification(chapter, created_at:)
      Notification.create!(user: @user, fiction: @fiction, chapter: chapter, kind: :new_chapter, source: :reading,
                           created_at: created_at)
    end
  end
end
