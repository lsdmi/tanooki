# frozen_string_literal: true

module Fictions
  # The "whole fiction as one EPUB" control in the Chapters tab header.
  module WholeEpubHelper
    # The eligibility when the signed-in reader can download the whole fiction, otherwise nil (guests get the
    # login card in the About sidebar instead).
    def whole_epub_eligibility(fiction)
      return unless user_signed_in?

      eligibility = Books::FictionEpubEligibility.for(fiction)
      eligibility if eligibility.eligible?
    end

    # Tells the reader how old the file is, so a stale one is no surprise.
    def whole_epub_version_label(eligibility)
      built_at = EpubExportRequest.ready_shared_built_at(eligibility)
      return t('fictions.chapters_tab.whole_epub.pending') unless built_at

      t('fictions.chapters_tab.whole_epub.version', date: l(built_at.to_date, format: '%-d %B %Y'))
    end

    # Nightly PrebuildFictionEpubsJob may queue a missing whole-fiction file for popular finished works.
    def whole_epub_prebuild_hint(eligibility)
      return unless eligibility
      return if Books::FictionEpubEligibility.disabled?
      return if EpubExportRequest.ready_shared_built_at(eligibility)

      t('fictions.chapters_tab.whole_epub.prebuild_hint')
    end
  end
end
