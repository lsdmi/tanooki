# frozen_string_literal: true

module Ui
  class BadgeComponentPreview < ViewComponent::Preview
    layout 'component_preview'

    # @label Variants
    def variants
      render_with_template(template: 'ui/badge_component_preview/variants')
    end
  end
end
