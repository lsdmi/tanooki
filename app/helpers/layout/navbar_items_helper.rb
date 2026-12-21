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
      ],
      user: [
        { d: 'M12 3 L16 7 L12 11 L8 7 Z' },
        { d: 'M4 21 V16 L8 13 H16 L20 16 V21 Z', opacity: '0.78' }
      ],
      search: [
        { d: 'M10 3 L17 10 L14 10 L10 6 Z' },
        { d: 'M17 10 L10 17 L10 14 L14 10 Z', opacity: '0.72' },
        { d: 'M10 17 L3 10 L6 10 L10 14 Z', opacity: '0.55' },
        { d: 'M3 10 L10 3 L10 6 L6 10 Z', opacity: '0.9' },
        { d: 'M13 13 L15.5 10.5 L17.75 12.75 L15.25 15.25 Z', opacity: '0.72' },
        { d: 'M15.25 15.25 L17.75 12.75 L19.5 14.5 L17 17 Z' }
      ],
      moon: [
        { d: 'M14 3 L8 4.5 L9.5 7 Z', opacity: '0.6' },
        { d: 'M8 4.5 L4 9 L7.5 12 L9.5 7 Z' },
        { d: 'M4 9 L3.5 15 L7.5 12 Z', opacity: '0.72' },
        { d: 'M3.5 15 L7 20 L9 17 L7.5 12 Z', opacity: '0.9' },
        { d: 'M7 20 L13 21 L9 17 Z', opacity: '0.55' }
      ],
      sun: [
        { d: 'M12 7.5 L16.5 12 L12 12 Z' },
        { d: 'M12 7.5 L7.5 12 L12 12 Z', opacity: '0.72' },
        { d: 'M16.5 12 L12 16.5 L12 12 Z', opacity: '0.55' },
        { d: 'M7.5 12 L12 16.5 L12 12 Z', opacity: '0.9' },
        { d: 'M12 1 L13.8 5.5 L10.2 5.5 Z' },
        { d: 'M12 23 L10.2 18.5 L13.8 18.5 Z' },
        { d: 'M1 12 L5.5 10.2 L5.5 13.8 Z' },
        { d: 'M23 12 L18.5 10.2 L18.5 13.8 Z' },
        { d: 'M19.07 4.93 L15.64 7.16 L16.84 8.36 Z', opacity: '0.6' },
        { d: 'M4.93 4.93 L7.16 8.36 L8.36 7.16 Z', opacity: '0.6' },
        { d: 'M19.07 19.07 L16.84 15.64 L15.64 16.84 Z', opacity: '0.6' },
        { d: 'M4.93 19.07 L7.16 15.64 L8.36 16.84 Z', opacity: '0.6' }
      ]
    }.freeze

    def navbar_primary_items
      [
        { path: fictions_path, label: 'Ранобе', icon: :book_open },
        { path: calendar_fictions_path, label: 'Календар', icon: :calendar },
        { path: alphabetical_fictions_path, label: 'Сховище', icon: :library }
      ]
    end

    def navbar_mobile_items
      [
        { path: root_path, label: 'Головна', icon: :duck },
        { path: fictions_path, label: 'Ранобе', icon: :book_open }
      ]
    end

    def origami_nav_icon(name, classes = 'size-5 shrink-0', **attributes)
      facets = ORIGAMI_NAV_ICONS.fetch(name)
      tag.svg(class: classes, viewBox: '0 0 24 24', fill: 'currentColor', aria: { hidden: true }, **attributes) do
        safe_join(facets.map { |facet| tag.path(**facet) })
      end
    end
  end
end
