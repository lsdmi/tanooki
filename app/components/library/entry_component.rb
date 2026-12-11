# frozen_string_literal: true

module Library
  # One /library row (Figma «Library entry» 10167:15051): cover, title, one meta line (what is new, else the reading
  # state), the next step and the shelf menu, which also holds the follow toggle. Only the cover and the title open
  # the fiction page; the button goes straight to reading. States: in progress, not started, caught up, and
  # licensed (stopped on a chapter the licence hides).
  #
  # `follow_state` (Library::FollowState) marks the cover with a dot and the meta line with the unread new chapters;
  # the row's button reads them (notification_read_controller.js). It also holds the reader's mute of the fiction.
  class EntryComponent < ViewComponent::Base
    include EntryComponentStyles
    include Layout::TurboDriveHelper

    def initialize(reading:, section:, viewer:, preload: false, follow_state: nil)
      super()
      @reading = reading
      @section = section
      @viewer = viewer
      @preload = preload
      @follow_state = follow_state
    end

    private

    attr_reader :reading, :section, :viewer, :preload

    delegate :fiction, to: :reading

    def unread
      @unread ||= @follow_state&.update_for(reading)
    end

    def mute
      @mute ||= @follow_state&.mute_for(reading)
    end

    def progress
      @progress ||= ContinueReadingPresenter.new(reading, viewer:)
    end

    def state
      @state ||= if progress.license_hidden? then :licensed
                 elsif progress.all_read? then :caught_up
                 elsif progress.started? then :in_progress
                 else :not_started
                 end
    end

    def meta
      @meta ||= unread ? unread_meta : reading_meta
    end

    # What is new, as it was in the inbox: «2 нові розділи · від розділу 85».
    def unread_meta
      number = chapter_number_of(unread.from_number)
      return t('library.entry.new_one', number:) if unread.count <= 1

      t('library.entry.new_many', count: unread.count, number:)
    end

    def reading_meta
      case state
      when :licensed then t('library.entry.licensed', number: chapter_number(reading.chapter))
      when :caught_up then t('library.entry.caught_up', **counts)
      when :not_started then t('library.entry.not_started', count: progress.total)
      else in_progress_meta
      end
    end

    def in_progress_meta
      chapter = progress.continue_chapter
      return t('library.entry.progress', **counts) unless chapter

      t('library.entry.in_progress', **counts, number: chapter_number(chapter))
    end

    def counts
      { read: progress.read_count, total: progress.total }
    end

    def progress_percent
      return 0 unless progress.total.positive?

      ((progress.read_count.to_f / progress.total) * 100).round.clamp(0, 100)
    end

    def row_class
      unread ? ROW_UNREAD : ROW
    end

    # A licensed work reads on in the official edition once the preview is done or out of reach.
    def action
      return :official if official_edition?
      return :chapters unless progress.continue_chapter

      { in_progress: :continue, not_started: :start }.fetch(state, :chapters)
    end

    def official_edition?
      fiction.licensed? && fiction.license_url.present? && %i[licensed caught_up].include?(state)
    end

    def continue_href
      chapter_path(progress.continue_chapter, resume: (1 if progress.resume?))
    end

    def continue_html
      html = turbo_drive_visit_data(preload:)
      unread ? html.deep_merge(data: { action: 'notification-read#mark' }) : html
    end

    def row_data
      data = { library_entry_state: state }
      return data unless unread

      data.merge(controller: 'notification-read', read: false,
                 notification_read_url_value: read_notification_path(unread.notification_id))
    end

    def cover_data
      { controller: 'lazy-image', lazy_image_target: 'image',
        lazy_image_url_value: helpers.cover_card_url(fiction.cover) }
    end

    def chapter_number(chapter) = chapter_number_of(chapter.number)

    def chapter_number_of(number) = Chapters::Formatting.format_decimal(number)
  end
end
