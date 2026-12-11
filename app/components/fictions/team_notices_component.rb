# frozen_string_literal: true

module Fictions
  # «Оголошення» in the About tab: every attached team's `notice`, each with the team's avatar and name
  # (Figma «Translator Note» 10076:5647). Team-wide notices only, no archive (D8).
  class TeamNoticesComponent < ViewComponent::Base
    include ExternalUrls::UrlsHelper
    include Meta::CoverUrlsHelper

    LINK_CLASS = 'font-semibold text-fg-brand underline decoration-brand/40 underline-offset-2 ' \
                 'hover:text-brand-hover hover:decoration-brand break-words'

    def initialize(fiction:)
      super()
      @fiction = fiction
    end

    def render?
      teams.any?
    end

    private

    attr_reader :fiction

    def teams
      @teams ||= Fictions::TeamsByChapters.call(fiction).select { |scanlator| scanlator.notice.present? }
    end
  end
end
