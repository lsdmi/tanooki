# frozen_string_literal: true

module Fictions
  # Catalog showcase strip: banner art with the fiction lettering as the only link.
  class ShowcaseSlideOverlayComponent < ViewComponent::Base
    include ShowcaseKitUrlsHelper

    def initialize(fiction:, href:, priority: true)
      super()
      @fiction = fiction
      @href = href
      @priority = priority
    end

    private

    attr_reader :fiction, :href, :priority

    def kit?
      fiction.showcase_kit_ready?
    end

    def banner_priority
      priority ? 'high' : 'auto'
    end

    def origin_badge?
      fiction.ukrainian?
    end
  end
end
