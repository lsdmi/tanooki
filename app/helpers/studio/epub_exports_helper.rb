# frozen_string_literal: true

module Studio
  # Labels for the Studio → EPUB export list (title, kind, preparing step).
  module EpubExportsHelper
    STEP_KEYS = {
      'building' => :building,
      'cover' => :cover,
      'colophon' => :colophon,
      'packaging' => :packaging
    }.freeze

    def epub_export_heading(export)
      # Always touch +fiction+ so Bullet sees the includes(:fiction) as used.
      fiction_title = export.fiction&.title
      return fiction_title if export.shared? && fiction_title.present?

      volume_heading(export, fiction_title) ||
        export.filename.to_s.delete_suffix('.epub').presence ||
        "EPUB ##{export.id}"
    end

    def epub_export_kind_label(export)
      t("studio.epub_exports.kind.#{epub_export_kind(export)}")
    end

    def epub_export_status_text(export)
      return preparing_status(export) if export.processing?

      export.status_label
    end

    def epub_export_error_text(export)
      export.error_message.presence || t('downloads.alerts.error')
    end

    private

    def epub_export_kind(export)
      return :whole if export.shared?
      return :volume if export.volume_title.present?

      :chapter
    end

    def volume_heading(export, fiction_title)
      return if export.volume_title.blank?

      [fiction_title, export.volume_title].compact_blank.join(' · ').presence
    end

    def preparing_status(export)
      step = humanize_processing_step(export.processing_step)
      return t('studio.epub_exports.preparing_with_step', step:) if step

      t('studio.epub_exports.preparing')
    end

    def humanize_processing_step(step)
      return if step.blank?

      key = STEP_KEYS[step] || step_key_from_pattern(step)
      t("studio.epub_exports.steps.#{key}") if key
    end

    def step_key_from_pattern(step)
      return :chapter if step.match?(/\Achapter \d/)
      return :images if step.include?('image')

      nil
    end
  end
end
