# frozen_string_literal: true

module Layout
  # Composes layout helpers: page context, stylesheets, adult gate,
  # SweetAlert, flash toasts, fragment cache keys, decoration backgrounds.
  module Helper
    include PageContextHelper
    include StylesheetsHelper
    include AdultContentHelper
    include SweetAlertHelper
    include FlashToastHelper
    include TurboFrameFlashHelper
    include TinymceAssetsHelper
    include LayoutFragmentKeysHelper
    include ThemeHelper
    include NewYearHelper
    include TurboDriveHelper
    include LazyBackgroundHelper
    include NavbarItemsHelper
  end
end
