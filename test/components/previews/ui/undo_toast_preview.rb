# frozen_string_literal: true

module Ui
  # `showUndoToast` from flash_toast.js. The toast attaches to <body>; the preview layout is already dark.
  class UndoToastPreview < ViewComponent::Preview
    # @label Read, unread and bulk
    def variants
      render_with_template(template: 'ui/undo_toast_preview/variants')
    end
  end
end
