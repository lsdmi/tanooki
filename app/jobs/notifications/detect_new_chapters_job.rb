# frozen_string_literal: true

module Notifications
  # Every 5 minutes (config/recurring.yml). A chapter goes live by being published, or by its scheduled time passing,
  # and no model callback fires for the second case. So the job asks the table: live chapters never announced.
  class DetectNewChaptersJob < ApplicationJob
    queue_as :default

    BATCH_SIZE = 100

    def perform
      failures = pending.in_batches(of: BATCH_SIZE).flat_map { |batch| announce_batch(batch) }

      Rails.logger.info("[Notifications::DetectNewChaptersJob] failed=#{failures.size}")
      raise BatchErrors, "#{failures.size} chapters failed: #{failures.first(5)}" if failures.any?
    end

    private

    # joins(:fiction) skips chapters of deleted fictions. They stay unstamped and are picked up again if restored.
    # preload(:fiction) keeps each batch to one fictions query, not one per chapter.
    def pending
      Chapter.released.joins(:fiction).preload(:fiction).where(notified_at: nil)
    end

    # One failing chapter must not hold back the rest. It is reported at the end of the run and retried next time.
    def announce_batch(batch)
      batch.filter_map do |chapter|
        ChapterFanout.call(chapter)
        nil
      rescue StandardError => e
        { chapter_id: chapter.id, error: e.message }
      end
    end
  end
end
