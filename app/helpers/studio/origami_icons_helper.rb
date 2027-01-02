# frozen_string_literal: true

module Studio
  # Origami-faceted 24 px icons for the studio navigation rail, matching the mobile navbar's paper-fold style.
  module OrigamiIconsHelper
    def studio_origami_icon(name, classes = 'size-5 shrink-0')
      facets = OrigamiIconPaths::MAP[name] || Layout::NavbarItemsHelper::ORIGAMI_NAV_ICONS.fetch(name)
      tag.svg(class: classes, viewBox: '0 0 24 24', fill: 'currentColor', aria: { hidden: true }) do
        safe_join(facets.map { |facet| tag.path(**facet.transform_keys { |key| key.to_s.tr('_', '-') }) })
      end
    end
  end
end
