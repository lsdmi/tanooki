# frozen_string_literal: true

module Fictions
  # Catalog showcase strip: banner art with the fiction lettering as the only link.
  class ShowcaseSlideOverlayComponent < ViewComponent::Base
    def initialize(fiction:, href:)
      super()
      @fiction = fiction
      @href = href
    end

    private

    attr_reader :fiction, :href

    def kit?
      fiction.showcase_kit_ready?
    end
  end
end
