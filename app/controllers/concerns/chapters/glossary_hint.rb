# frozen_string_literal: true

module Chapters
  # Loads glossary entries for the chapter form hint when the current user may edit the fiction.
  module GlossaryHint
    extend ActiveSupport::Concern

    private

    def load_glossary_hint
      fiction = @chapter&.fiction || Fiction.friendly.find_by(slug: params[:fiction])
      return unless fiction && current_user.manages_fiction?(fiction)

      @glossary_fiction = fiction
      @glossary_entries = fiction.glossary_entries.to_a
    end
  end
end
