# frozen_string_literal: true

# Frame HTML omits layout flash toasts. A redirect that lands on a frame
# request must render the full page and ask Turbo to visit it, otherwise
# the toast appears only after a manual reload.
module TurboFrameFlashReload
  extend ActiveSupport::Concern

  included do
    layout :layout_for_turbo_frame_flash
  end

  private

  def layout_for_turbo_frame_flash
    return 'turbo_rails/frame' if turbo_frame_request? && !layout_flash_pending?

    'application'
  end

  def layout_flash_pending?
    flash[:notice].present? || flash[:alert].present? || flash[:error].present?
  end
end
