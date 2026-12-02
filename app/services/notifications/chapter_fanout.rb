# frozen_string_literal: true

module Notifications
  # Announces one chapter to its eligible readers, then stamps chapters.notified_at. Safe to run twice: the unique
  # index on (user_id, chapter_id, kind) turns a repeated insert into a no-op, and the stamp is written last.
  class ChapterFanout
    BATCH_SIZE = 1_000

    def self.call(chapter)
      new(chapter).call
    end

    def initialize(chapter)
      @chapter = chapter
    end

    def call
      # Deleted, drafted or not yet live since detection: leave unstamped, so it is announced when it goes live.
      return unless Chapter.released.exists?(@chapter.id)

      fiction = @chapter.fiction
      return if fiction.nil?

      # A license takedown is a decision, not a delay: stamp it so the detector stops picking it up.
      announce(fiction) unless @chapter.license_hidden?
      stamp_notified
    end

    private

    def announce(fiction)
      Subscribers.for(@chapter).in_batches(of: BATCH_SIZE) do |batch|
        user_ids = ReaderVisibility.call(user_ids: batch.pluck(:user_id), fiction:)
        insert_rows(user_ids) if user_ids.any?
      end
    end

    def insert_rows(user_ids)
      now = Time.current
      rows = user_ids.map do |user_id|
        { user_id:, fiction_id: @chapter.fiction_id, chapter_id: @chapter.id,
          kind: 'new_chapter', source: 'reading', created_at: now }
      end

      # MySQL has no conflict target, so insert_all skips duplicates (INSERT IGNORE). The unique index on
      # (user_id, chapter_id, kind) is what guarantees one row per reader and chapter. Bulk write on purpose: no
      # per-row validations or callbacks, and the rows are built here, not taken from input.
      Notification.insert_all(rows)
    end

    # update_all on purpose: stamping must not run Chapter callbacks, which invalidate caches on every save.
    def stamp_notified
      Chapter.where(id: @chapter.id).update_all(notified_at: Time.current)
    end
  end
end
