# frozen_string_literal: true

module Chapters
  # Chapter form fields and display labels.
  module FormHelper
    delegate :format_decimal, to: :'Chapters::Formatting'

    def title_includes_rozdil?(title)
      return true if title.blank?

      title.match?(/Розділ/i)
    end

    # Live and scheduled chapters update the public body on submit; Зберегти stays off those forms.
    def show_chapter_draft_save?(chapter)
      chapter.new_record? || chapter.draft?
    end

    # A draft save redirects back to the edit page, so a referer-based :back would loop there.
    def chapter_composer_back_path(fiction, page: nil)
      return studio_index_path(tab: 'writings') unless fiction && current_user.manages_fiction?(fiction)

      reading_path(fiction, page:)
    end

    def show_chapter_unpublish?(chapter)
      chapter.persisted? && chapter.published?
    end

    # Date, time and button label for copying the latest chapter's schedule, or nil when nothing fits.
    def chapter_publish_suggestion(fiction)
      moment = Chapters::PublishSuggestion.call(fiction)&.in_time_zone
      return if moment.nil?

      { date: moment.strftime('%Y-%m-%d'), time: moment.strftime('%H:%M'), label: l(moment, format: :long) }
    end

    # Every minute of the day (00:00–23:59, 24h labels). Includes +selected+ if it is off the list (legacy or
    # suggested times), so the select can still show it.
    def chapter_publish_time_select_options(selected = nil)
      slots = (0...(24 * 60)).map { |minute| format('%<hour>02d:%<minute>02d', hour: minute / 60, minute: minute % 60) }
      options = slots.map { |t| [t, t] }
      options.unshift([selected, selected]) if selected.present? && slots.exclude?(selected)
      options
    end
  end
end
