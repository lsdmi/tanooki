# frozen_string_literal: true

module Ui
  # `showFlashToast` from flash_toast.js. Attaches to <body>, so use the theme toggle for dark mode.
  class FlashToastPreview < ViewComponent::Preview
    # @label Notice, alert, error
    def variants
      render_with_template(template: 'ui/flash_toast_preview/variants')
    end
  end
end
