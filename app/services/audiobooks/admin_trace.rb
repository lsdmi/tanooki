# frozen_string_literal: true

module Audiobooks
  # Owner queue snapshot: pending requests, ready/failed files, and this month's ready chars.
  class AdminTrace
    Snapshot = Data.define(:queue, :ready, :failed, :month_chars)

    def self.call
      new.call
    end

    def call
      Snapshot.new(
        queue: AudiobookRequest.pending.count,
        ready: ChapterAudio.ready.count,
        failed: ChapterAudio.failed.count,
        month_chars: month_ready_chars
      )
    end

    private

    def month_ready_chars
      ChapterAudio.ready.where(generated_at: Time.current.all_month).sum(:char_count)
    end
  end
end
