# frozen_string_literal: true

module AiTranslationMarkers
  # Public bot mark next to a team, and the guest hide hint on a fiction page.
  module PublicHelper
    def ai_translation_mark(fiction, scanlator, key:, html_class: nil, popover: true)
      return unless ai_translation_marked?(fiction, scanlator)

      render 'ai_translation_markers/mark',
             fiction_id: fiction_id_for(fiction), scanlator:, key:, html_class:, popover:
    end

    def ai_translation_guest_hint?(fiction, user: current_user)
      user.nil? && ai_translation_any_marked?(fiction)
    end

    def ai_toc_listed(fiction, chapters)
      ai_toc_visibility(fiction).listed(chapters)
    end

    def ai_toc_hidden_selection?(fiction, team_filter)
      visibility = ai_toc_visibility(fiction)
      return visibility.active? unless team_filter&.active?

      visibility.hidden_team?(team_filter.value)
    end

    private

    def ai_translation_marked?(fiction, scanlator)
      Marks.marked?(fiction_id_for(fiction), scanlator.id)
    end

    def ai_translation_any_marked?(fiction)
      Marks.any_marked?(fiction_id_for(fiction))
    end

    def fiction_id_for(fiction)
      fiction.respond_to?(:id) ? fiction.id : fiction
    end

    def ai_toc_visibility(fiction)
      hide = respond_to?(:current_content_filter) && current_content_filter.hide_ai_translations
      TocVisibility.new(fiction, hide:)
    end
  end
end
