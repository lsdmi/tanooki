# frozen_string_literal: true

module Notifications
  # Daily: delete notifications older than Notification::RETENTION (config/recurring.yml). Batched so the delete
  # never holds one long lock on the table.
  class PurgeOldJob < ApplicationJob
    queue_as :default

    BATCH_SIZE = 1_000

    def perform
      deleted = 0
      Notification.where(created_at: ...Notification::RETENTION.ago).in_batches(of: BATCH_SIZE) do |batch|
        deleted += batch.delete_all
      end
      Rails.logger.info("[Notifications::PurgeOldJob] deleted=#{deleted}")
    end
  end
end
