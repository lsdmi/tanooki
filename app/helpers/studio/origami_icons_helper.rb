# frozen_string_literal: true

module Studio
  # Origami-faceted 24 px icons for the studio navigation rail, matching the mobile navbar's paper-fold style.
  module OrigamiIconsHelper
    STUDIO_ORIGAMI_ICONS = {
      inbox: [
        { d: 'M12 3 L19 10 L21 17 H12 Z' },
        { d: 'M12 3 L5 10 L3 17 H12 Z', opacity: '0.72' },
        { d: 'M9 19 H15 L12 22 Z', opacity: '0.58' }
      ],
      publications: [
        { d: 'M4 3 H14 L20 9 V21 H4 Z', opacity: '0.62' },
        { d: 'M14 3 L20 9 H14 Z' },
        { d: 'M7 11 H15 V13 H7 Z' },
        { d: 'M7 15 H17 V17 H7 Z' }
      ],
      epub_exports: [
        { d: 'M12 3 V16 L6 10 H10 V3 Z' },
        { d: 'M12 3 H14 V10 H18 L12 16 Z', opacity: '0.68' },
        { d: 'M3 16 L6 19 H18 L21 16 V21 H3 Z', opacity: '0.82' }
      ],
      teams: [
        { d: 'M9 3 L13 7 L9 11 L5 7 Z' },
        { d: 'M2 20 L5 13 H13 L16 20 Z' },
        { d: 'M16 5 L19 8 L16 11 L13 8 Z', opacity: '0.65' },
        { d: 'M14 13 H19 L22 20 H17 Z', opacity: '0.58' }
      ],
      profile: [
        { d: 'M12 3 L7 8 L12 12 Z' },
        { d: 'M12 3 L17 8 L12 12 Z', opacity: '0.68' },
        { d: 'M12 14 L5 15 L3 21 H12 Z', opacity: '0.74' },
        { d: 'M12 14 L19 15 L21 21 H12 Z' }
      ],
      settings: [
        { d: 'M3 5 H21 V7 H3 Z', opacity: '0.55' },
        { d: 'M9 3 L12 6 L9 9 L6 6 Z' },
        { d: 'M3 11 H21 V13 H3 Z', opacity: '0.55' },
        { d: 'M15 9 L18 12 L15 15 L12 12 Z' },
        { d: 'M3 17 H21 V19 H3 Z', opacity: '0.55' },
        { d: 'M9 15 L12 18 L9 21 L6 18 Z' }
      ],
      access: [
        { d: 'M7 10 V7 L10 3 H14 L17 7 V10 H14 V7 L13 6 H11 L10 7 V10 Z', opacity: '0.62' },
        { d: 'M4 10 H12 V21 H4 Z' },
        { d: 'M12 10 H20 V21 H12 Z', opacity: '0.74' }
      ],
      pokemons: [
        { d: 'M6 6 L8 9 L6 12 L4 9 Z', opacity: '0.72' },
        { d: 'M10 3 L12 6 L10 9 L8 6 Z' },
        { d: 'M15 3 L17 6 L15 9 L13 6 Z', opacity: '0.72' },
        { d: 'M19 7 L21 10 L19 13 L17 10 Z' },
        { d: 'M12 10 L6 15 L8 21 H12 Z' },
        { d: 'M12 10 L18 15 L16 21 H12 Z', opacity: '0.72' }
      ],
      warning: [
        { d: 'M12 2 L2 21 H12 Z', opacity: '0.52' },
        { d: 'M12 2 L22 21 H12 Z', opacity: '0.32' },
        { d: 'M11 8 H13 L12.6 14.5 H11.4 Z' },
        { d: 'M12 16 L13.5 17.5 L12 19 L10.5 17.5 Z' }
      ],
      plus: [
        { d: 'M9 3 H15 V9 Z' },
        { d: 'M9 3 L15 9 H9 Z', opacity: '0.72' },
        { d: 'M15 9 H21 V15 Z', opacity: '0.9' },
        { d: 'M15 9 L21 15 H15 Z', opacity: '0.6' },
        { d: 'M9 15 H15 L9 21 Z' },
        { d: 'M15 15 V21 H9 Z', opacity: '0.72' },
        { d: 'M3 9 H9 V15 Z', opacity: '0.9' },
        { d: 'M3 9 L9 15 H3 Z', opacity: '0.6' },
        { d: 'M9 9 H15 V15 H9 Z', opacity: '0.8' }
      ],
      edit: [
        { d: 'M15 3 L21 9 L18 12 L12 6 Z' },
        { d: 'M12 6 L18 12 L9 21 L6 18 Z', opacity: '0.76' },
        { d: 'M12 6 L6 12 L3 15 L6 18 Z', opacity: '0.52' },
        { d: 'M3 15 L9 21 L3 21 Z' }
      ],
      chapters: [
        { d: 'M5 3 H12 V16 L5 21 Z' },
        { d: 'M12 3 H19 V21 L12 16 Z', opacity: '0.65' }
      ],
      trash: [
        { d: 'M9 3 H15 L16 6 H8 Z', opacity: '0.65' },
        { d: 'M4 6 H20 V8 H4 Z' },
        { d: 'M6 8 H12 V21 H7 Z' },
        { d: 'M12 8 H18 L17 21 H12 Z', opacity: '0.68' }
      ],
      calendar: [
        { d: 'M7 2 H9.5 V6 H7 Z' },
        { d: 'M14.5 2 H17 V6 H14.5 Z' },
        { d: 'M3 5 H21 V10 H3 Z' },
        { d: 'M3 10 H12 V21 H3 Z', opacity: '0.68' },
        { d: 'M12 10 H21 V16 L16 21 H12 Z', opacity: '0.45' },
        { d: 'M16 16 H21 L16 21 Z' }
      ]
    }.freeze

    def studio_origami_icon(name, classes = 'size-5 shrink-0')
      facets = STUDIO_ORIGAMI_ICONS[name] || Layout::NavbarItemsHelper::ORIGAMI_NAV_ICONS.fetch(name)
      tag.svg(class: classes, viewBox: '0 0 24 24', fill: 'currentColor', aria: { hidden: true }) do
        safe_join(facets.map { |facet| tag.path(**facet) })
      end
    end
  end
end
