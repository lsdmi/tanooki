# frozen_string_literal: true

module Layout
  # Asks Turbo to treat a flash-bearing frame response as a full page visit.
  module TurboFrameFlashHelper
    def turbo_frame_flash_reload?
      turbo_frame_request_id.present? && layout_flash_toast_pending?
    end

    private

    def layout_flash_toast_pending?
      flash[:notice].present? || flash[:alert].present? || flash[:error].present?
    end
  end
end
