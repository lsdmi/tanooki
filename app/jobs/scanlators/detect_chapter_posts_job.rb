# frozen_string_literal: true

module Scanlators
  # Every 5 minutes. Catches scheduled releases and posts the immediate job missed.
  class DetectChapterPostsJob < ApplicationJob
    queue_as :default

    BATCH_SIZE = 100

    def perform
      TelegramReady.refresh_waiting
      failures = pending.in_batches(of: BATCH_SIZE).flat_map { |batch| announce_batch(batch) }

      Rails.logger.info("[Scanlators::DetectChapterPostsJob] failed=#{failures.size}")
      raise BatchErrors, "#{failures.size} chapters failed: #{failures.first(5)}" if failures.any?
    end

    UNPOSTED_SQL = <<~SQL.squish
      NOT EXISTS (
        SELECT 1 FROM scanlator_chapter_posts
        WHERE scanlator_chapter_posts.chapter_id = chapters.id
          AND scanlator_chapter_posts.scanlator_id = scanlators.id
      )
    SQL

    private

    def pending
      Chapter.released
             .joins(:scanlators)
             .merge(Scanlator.telegram_ready)
             .where(UNPOSTED_SQL)
             .distinct
             .preload(:fiction, :scanlators)
    end

    def announce_batch(batch)
      batch.filter_map do |chapter|
        AnnounceChapter.call(chapter)
        nil
      rescue StandardError => e
        { chapter_id: chapter.id, error: e.message }
      end
    end
  end
end
