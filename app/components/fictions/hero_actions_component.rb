# frozen_string_literal: true

module Fictions
  # Hero band buttons and progress line (Figma «Hero band» 10088:10422 → Actions). Re-rendered on its own by
  # ReadingProgressesController#update_status, so a shelf change also refreshes «Читати знову» and the progress line.
  # Guests get the cached markup; `guest-continue` swaps in «Продовжити» from the reading record on their device.
  class HeroActionsComponent < ViewComponent::Base
    include Layout::TurboDriveHelper
    include Library::ReadingStateHelper
    include Ui::StrokeIconHelper

    DOM_ID = 'fiction-hero-actions'

    def initialize(fiction:, presenter:, user:)
      super()
      @fiction = fiction
      @presenter = presenter
      @user = user
    end

    private

    attr_reader :fiction, :presenter, :user

    delegate :first_chapter, :reading_progress, :continue_reading, :reading_started?, to: :presenter, private: true

    def guest?
      user.nil?
    end

    def cta_kind
      if continue_reading&.all_read?
        :reread if first_chapter
      elsif reading_started? && continue_reading.continue_chapter
        :continue
      elsif first_chapter
        :read
      end
    end

    # A licensed work reads on in the official edition; its preview stays in the Chapters tab (Figma 10114:8901).
    def cta?
      !fiction.licensed? && cta_kind.present?
    end

    def cta_href
      return chapter_path(first_chapter) unless cta_kind == :continue

      chapter_path(continue_reading.continue_chapter, resume: (1 if continue_reading.resume?))
    end

    def cta_label
      case cta_kind
      when :continue then t('fictions.hero.cta.continue', number: chapter_number(continue_reading.continue_chapter))
      when :reread then t('fictions.hero.cta.reread')
      else read_label
      end
    end

    def read_label
      t('fictions.hero.cta.read', number: chapter_number(first_chapter))
    end

    def cta_html
      data = guest? ? { guest_continue_target: 'link' } : {}
      turbo_drive_visit_data(preload: true).deep_merge(data:, class: 'w-full md:w-auto')
    end

    def stopped_past_license?
      reading_progress&.chapter&.license_hidden? || false
    end

    # Without a read button here, the official edition is the read button.
    def official_edition_label
      t('fictions.license.read_official') unless cta?
    end

    def guest_continue_attributes
      return {} unless guest? && cta?

      { data: guest_continue_data(fiction, first_chapter, read_label:) }
    end

    def chapter_number(chapter)
      Chapters::Formatting.format_decimal(chapter.number)
    end

    def shelf_status
      reading_progress&.status&.to_sym
    end

    def shelf_label
      return t('fictions.hero.library.add') unless shelf_status

      t('fictions.hero.library.current', status: status_label_for(shelf_status))
    end

    def shelf_sheet_title
      shelf_status ? t('fictions.hero.library.move_to') : t('fictions.hero.library.add')
    end

    # Only a reader who has the fiction on a shelf can be notified, so the follow switch lives in the shelf menu.
    def follow_mute
      return @follow_mute if defined?(@follow_mute)

      @follow_mute = user.notification_mutes.find_by(fiction_id: fiction.id)
    end

    def status_path
      update_status_fiction_reading_progress_path(fiction)
    end

    def login_path
      new_user_session_path(return_to: fiction_path(fiction))
    end

    def share_url
      helpers.fiction_url(fiction)
    end

    def share_text
      t('fictions.hero.share.text', title: fiction.title)
    end

    # «востаннє» is the last chapter visit; a shelf change also touches updated_at, so it is not a fallback.
    def reading_progress_line
      return unless reading_started? && continue_reading.total.positive?

      counts = { read: continue_reading.read_count, total: continue_reading.total }
      visited_at = reading_progress.resume_at
      return t('fictions.hero.progress', **counts) unless visited_at

      t('fictions.hero.progress_with_time', **counts, time: time_ago_in_words(visited_at, locale: :uk))
    end

    def reading_progress_percent
      return 0 unless reading_started? && continue_reading.total.positive?

      ((continue_reading.read_count.to_f / continue_reading.total) * 100).ceil.clamp(0, 100)
    end

    def licensed_progress_line(short: false)
      t(short ? 'fictions.hero.progress_licensed_short' : 'fictions.hero.progress_licensed',
        number: chapter_number(reading_progress.chapter))
    end
  end
end
