# frozen_string_literal: true

module Scanlators
  # Connecting a channel or the bot must not dump the team's back catalogue into Telegram.
  class StampExistingReleases
    def self.call(scanlator)
      new(scanlator).call
    end

    def initialize(scanlator)
      @scanlator = scanlator
    end

    def call
      now = Time.current
      rows = released_chapter_ids.map do |chapter_id|
        { scanlator_id: scanlator.id, chapter_id:, posted_at: now, created_at: now, updated_at: now }
      end
      # Unique (scanlator_id, chapter_id) makes a repeated stamp a no-op; rows are built here, not from input.
      ScanlatorChapterPost.insert_all(rows) if rows.any?
    end

    private

    attr_reader :scanlator

    def released_chapter_ids
      scanlator.chapters.released.where.not(id: scanlator.scanlator_chapter_posts.select(:chapter_id)).pluck(:id)
    end
  end
end
