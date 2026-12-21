# frozen_string_literal: true

module Ui
  # `showFlashToast` from flash_toast.js. Attaches to <body>; the preview layout is already dark.
  class FlashToastPreview < ViewComponent::Preview
    # @label Notice, alert, error
    def variants
      render_with_template(template: 'ui/flash_toast_preview/variants')
    end
  end
end
