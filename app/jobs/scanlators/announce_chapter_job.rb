# frozen_string_literal: true

module Scanlators
  # Immediate (or wait_until schedule) cross-post after Chapters::Persist. Detector is the safety net.
  class AnnounceChapterJob < ApplicationJob
    queue_as :default
    discard_on ActiveRecord::RecordNotFound

    def perform(chapter_id)
      AnnounceChapter.call(Chapter.find(chapter_id))
    end
  end
end
