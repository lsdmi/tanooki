# frozen_string_literal: true

module Books
  # Nightly: queue whole-fiction EPUB builds for popular finished fictions without a current file
  # (config/recurring.yml). The builds themselves run one at a time on the heavy queue.
  class PrebuildFictionEpubsJob < ApplicationJob
    queue_as :default

    def perform
      result = FictionEpubPrebuilder.call
      Rails.logger.info("[PrebuildFictionEpubsJob] built=#{result.built.size} fictions=#{result.built} " \
                        "skipped=#{result.skipped.inspect}")
    end
  end
end
