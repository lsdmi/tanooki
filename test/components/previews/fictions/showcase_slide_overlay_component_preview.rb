# frozen_string_literal: true

module Fictions
  class ShowcaseSlideOverlayComponentPreview < ViewComponent::Preview
    # @label Banner and lettering
    def full
      render Fictions::ShowcaseSlideOverlayComponent.new(
        fiction: preview_fiction,
        href: '#'
      )
    end

    private

    def preview_fiction
      Fiction.includes(:banner_attachment, :lettering_attachment).detect(&:showcase_kit_ready?) || Fiction.first
    end
  end
end
