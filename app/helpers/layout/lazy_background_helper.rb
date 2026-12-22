# frozen_string_literal: true

module Layout
  # Inline CSS background-image for above-fold brand washes so LCP is not stuck on lazy discovery.
  module LazyBackgroundHelper
    def eager_decoration_background(filename, html_class:, **html)
      {
        class: html_class,
        style: "background-image: url(#{decoration_eager_url(filename)})",
        **html
      }
    end

    def decoration_small_filename(filename)
      filename.sub(/(\.[A-Za-z0-9]+)\z/, '-sm\1')
    end

    def decoration_eager_url(filename)
      small = decoration_small_filename(filename)
      asset_path(decoration_asset?(small) ? small : filename)
    end

    private

    def decoration_asset?(filename)
      Rails.application.assets.load_path.find(filename).present?
    end
  end
end
