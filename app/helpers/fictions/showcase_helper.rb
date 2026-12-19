# frozen_string_literal: true

module Fictions
  # Read CTA for the catalog showcase: first chapter, or the signed-in reader's continue target.
  module ShowcaseHelper
    def showcase_read_href(fiction)
      target = showcase_read_target(fiction)
      return fiction_path(fiction) unless target

      chapter_path(target[:chapter], **{ resume: target[:resume] }.compact)
    end

    def showcase_read_chapter(fiction)
      showcase_read_target(fiction)&.fetch(:chapter)
    end

    def showcase_read_label(fiction)
      key = showcase_read_target(fiction)&.fetch(:continuing) ? 'continue' : 'read'
      I18n.t("fictions.showcase.#{key}")
    end

    def showcase_continue_note(fiction)
      target = showcase_read_target(fiction)
      return unless target&.fetch(:continuing)

      I18n.t('fictions.showcase.stopped_at', chapter: target[:chapter].display_title_no_volume)
    end

    private

    def showcase_read_target(fiction)
      showcase_read_targets[fiction.id] ||= build_showcase_read_target(fiction)
    end

    def showcase_read_targets
      request.env['tanooki.showcase_read_targets'] ||= {}
    end

    def build_showcase_read_target(fiction)
      first = ordered_chapters(fiction, viewer: current_user).first
      return unless first

      continue_showcase_target(fiction) || start_showcase_target(first)
    end

    def start_showcase_target(chapter)
      { chapter:, resume: nil, continuing: false }
    end

    def continue_showcase_target(fiction)
      return unless current_user

      progress = showcase_reading_progress(fiction)
      return unless progress

      presenter = Library::ContinueReadingPresenter.new(progress, viewer: current_user)
      chapter = presenter.continue_chapter
      return unless presenter.started? && chapter && !presenter.all_read?

      { chapter:, resume: (1 if presenter.resume?), continuing: true }
    end

    def showcase_reading_progress(fiction)
      current_user.readings.includes(:chapter, :fiction).find_by(fiction_id: fiction.id)
    end
  end
end
