# frozen_string_literal: true

module Root
  class HeroButtonsComponentPreview < ViewComponent::Preview
    # Four hero CTA directions on a dark background. Pick one and it replaces the buttons in root/_hero.
    # @label Compare variants
    def compare
      render_with_template(template: 'root/hero_buttons_component_preview/compare')
    end
  end
end
