# frozen_string_literal: true

module Audiobooks
  # Reader and audio-page visibility: who may hear a ready file, and when the player stays hidden.
  module VisibilityHelper
    def audiobook_library_open?
      ListenAccess.library?(current_user)
    end

    def audiobook_reader_hidden?(chapter)
      chapter.license_hidden? || age_rating_reader_gate?(chapter.fiction) || !Delivery.available?(chapter)
    end

    def audiobook_can_listen?(chapter)
      return false if current_user.blank? || audiobook_reader_hidden?(chapter)

      ListenAccess.status(user: current_user, chapter:, age_gate_passed: audiobook_age_gate_passed?) == :ok
    end

    def audiobook_promo_link?(chapter)
      Delivery.available?(chapter) && !audiobook_can_listen?(chapter) &&
        !chapter.license_hidden? && !age_rating_reader_gate?(chapter.fiction)
    end

    def audiobook_request_strip?(chapter)
      return false if audiobook_library_open?
      return false if chapter.license_hidden? || age_rating_reader_gate?(chapter.fiction)
      return true if audiobook_pending_request?(chapter)

      !Delivery.available?(chapter) && ChapterEligibility.skip_reason(chapter).nil?
    end

    def audiobook_pending_request?(chapter)
      current_user.present? && current_user.audiobook_requests.pending.exists?(fiction: chapter.fiction)
    end

    def audiobook_next_listenable(chapter)
      nxt = ::Library::ChapterNavigation.following_chapter(chapter.fiction, chapter, viewer: current_user)
      return if nxt.blank?

      nxt = Chapter.includes(:chapter_audio, :fiction).find(nxt.id)
      nxt if audiobook_can_listen?(nxt)
    end

    def audiobook_age_gate_passed?
      adult_content_acknowledged?
    end

    def audiobook_chapter_count_word(count)
      return 'розділ' if count == 1
      return 'розділи' if (2..4).cover?(count % 10) && !(12..14).cover?(count % 100)

      'розділів'
    end

    def audiobook_duration_label(chapter)
      seconds = chapter.chapter_audio&.duration_seconds.to_i
      return if seconds <= 0

      minutes = [(seconds / 60.0).round, 1].max
      "#{minutes} хв"
    end

    def audiobook_chapter_short_label(chapter)
      parts = []
      parts << "Том #{Chapters::Formatting.format_decimal(chapter.volume_number)}" if chapter.volume_number&.nonzero?
      parts << "Розділ #{Chapters::Formatting.format_decimal(chapter.number)}"
      parts.join(' · ')
    end

    def audiobook_catalog_span(chapters)
      return if chapters.blank?

      first = audiobook_chapter_short_label(chapters.first)
      last = audiobook_chapter_short_label(chapters.last)
      first == last ? first : "#{first} — #{last}"
    end

    def audiobook_catalog_duration_label(chapters)
      seconds = chapters.sum { |chapter| chapter.chapter_audio&.duration_seconds.to_i }
      return if seconds <= 0

      minutes = [(seconds / 60.0).round, 1].max
      "#{minutes} хв"
    end

    def audiobook_clock_label(seconds)
      seconds = seconds.to_i
      hours = seconds / 3600
      minutes = (seconds % 3600) / 60
      rest = (seconds % 60).to_s.rjust(2, '0')
      return "#{hours}:#{minutes.to_s.rjust(2, '0')}:#{rest}" if hours.positive?

      "#{minutes}:#{rest}"
    end
  end
end
