# frozen_string_literal: true

module AiTranslationMarkers
  # Studio labels and pair rows for the works list.
  module StudioHelper
    def ai_translation_studio_board(fictions)
      StudioBoard.new(user: current_user, fictions:)
    end

    def ai_translation_state_label(state)
      t("ai_translation_markers.states.#{state}")
    end

    def ai_translation_studio_dom_id(fiction)
      "ai_assist_fiction_#{fiction.id}"
    end

    def ai_translation_show_team?(rows)
      rows.many? || current_user.admin?
    end

    def ai_translation_collapse_pairs?(rows)
      current_user.admin? && rows.many?
    end

    def ai_translation_admin_summary(rows)
      teams = t('ai_translation_markers.studio.team_count', count: rows.size)
      unspecified = rows.count { |row| row.pair.ai_assist.nil? }
      return t('ai_translation_markers.studio.summary_unspecified', teams:) if unspecified == rows.size
      return teams if unspecified.zero?

      t('ai_translation_markers.studio.summary_partial', teams:, count: unspecified)
    end
  end
end
