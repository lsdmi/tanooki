# frozen_string_literal: true

module Layout
  # Site chrome stays dark. The chapter reader keeps its own light/dark choice.
  module ThemeHelper
    READER_THEME_COOKIE = :reader_theme
    DARK_THEME_COLOR = '#18181b'
    READER_LIGHT_THEME_COLOR = '#fafaf9'

    def dark_theme?
      return reader_theme != 'light' if immersive_reader_layout?

      true
    end

    def theme_color
      dark_theme? ? DARK_THEME_COLOR : READER_LIGHT_THEME_COLOR
    end

    def reader_theme
      cookies[READER_THEME_COOKIE].presence_in(%w[light dark]) || 'dark'
    end
  end
end
