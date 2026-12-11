# frozen_string_literal: true

module Layout
  # Primary site sections and origami-faceted icons shared by the top navbar and mobile bottom tab bar.
  module NavbarItemsHelper
    ORIGAMI_NAV_ICONS = {
      book_open: [
        { d: 'M2 5 L11 8 L11 20 L2 17 Z' },
        { d: 'M22 5 L13 8 L13 20 L22 17 Z', opacity: '0.68' },
        { d: 'M13 8 L18 3 L18 14 L13 17 Z' }
      ],
      calendar: [
        { d: 'M3 4 H21 V8 H3 Z' },
        { d: 'M3 10 H21 V15 L15 21 H3 Z', opacity: '0.78' },
        { d: 'M16 21 L21 16 H16 Z' }
      ],
      library: [
        { d: 'M3 4 H8 V20 H3 Z' },
        { d: 'M10 6 H14 V20 H10 Z', opacity: '0.72' },
        { d: 'M16 4 L21 6 L19 20 L15 20 Z' }
      ],
      message_circle: [
        { d: 'M2 4 H13 L22 12 V16 H10 L4 21 V16 H2 Z' },
        { d: 'M14 4 H22 V11 Z', opacity: '0.55' }
      ]
    }.freeze

    def navbar_primary_items
      [
        { path: fictions_path, label: 'Ранобе', icon: :book_open },
        { path: calendar_fictions_path, label: 'Календар', icon: :calendar },
        { path: alphabetical_fictions_path, label: 'Сховище', icon: :library }
      ]
    end

    def origami_nav_icon(name, classes = 'size-5 shrink-0')
      facets = ORIGAMI_NAV_ICONS.fetch(name)
      tag.svg(class: classes, viewBox: '0 0 24 24', fill: 'currentColor', aria: { hidden: true }) do
        safe_join(facets.map { |facet| tag.path(**facet) })
      end
    end
  end
end
