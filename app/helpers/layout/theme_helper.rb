# frozen_string_literal: true

module Layout
  # Site chrome follows the saved light/dark choice and stays dark until someone switches.
  # The chapter reader keeps its own cookie so a light catalog does not repaint a chapter.
  module ThemeHelper
    SITE_THEME_COOKIE = :color_theme
    READER_THEME_COOKIE = :reader_theme
    DARK_THEME_COLOR = '#18181b'
    LIGHT_THEME_COLOR = '#f8fafc'
    READER_LIGHT_THEME_COLOR = '#fafaf9'

    def dark_theme?
      return reader_theme != 'light' if immersive_reader_layout?

      site_theme != 'light'
    end

    def theme_color
      return dark_theme? ? DARK_THEME_COLOR : READER_LIGHT_THEME_COLOR if immersive_reader_layout?

      dark_theme? ? DARK_THEME_COLOR : LIGHT_THEME_COLOR
    end

    def site_theme
      cookies[SITE_THEME_COOKIE].presence_in(%w[light dark]) || 'dark'
    end

    def reader_theme
      cookies[READER_THEME_COOKIE].presence_in(%w[light dark]) || 'dark'
    end
  end
end
