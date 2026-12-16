# frozen_string_literal: true

module Books
  # Shared CSS for title page, contents, volume breaks, and colophon.
  module EpubFrontMatterCss
    module_function

    def read
      @read ||= Rails.root.join('app/assets/stylesheets/epub_cover.css').read
    end
  end
end
