# frozen_string_literal: true

module Ui
  # Inline 24 px Lucide stroke icons by name. Decorative: hidden from assistive tech.
  module StrokeIconHelper
    STROKE_ICON_PATHS = {
      arrow_down: ['M12 5v14', 'm19 12-7 7-7-7'],
      arrow_down_up: ['m3 16 4 4 4-4', 'M7 20V4', 'm21 8-4-4-4 4', 'M17 4v16'],
      arrow_up: ['m5 12 7-7 7 7', 'M12 19V5'],
      book_open: ['M12 7v14',
                  'M3 18a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1h5a4 4 0 0 1 4 4 4 4 0 0 1 4-4h5a1 1 0 0 1 1 1v13' \
                  'a1 1 0 0 1-1 1h-6a3 3 0 0 0-3 3 3 3 0 0 0-3-3z'],
      bell: ['M10.268 21a2 2 0 0 0 3.464 0',
             'M3.262 15.326A1 1 0 0 0 4 17h16a1 1 0 0 0 .738-1.674C19.41 13.956 18 12.499 18 8A6 6 0 0 0 6 8' \
             'c0 4.499-1.411 5.956-2.738 7.326'],
      bell_off: ['M10.268 21a2 2 0 0 0 3.464 0',
                 'M17 17H4a1 1 0 0 1-.74-1.673C4.59 13.956 6 12.499 6 8a6 6 0 0 1 .258-1.742',
                 'm2 2 20 20',
                 'M8.668 3.01A6 6 0 0 1 18 8c0 2.687.77 4.653 1.707 6.05'],
      bookmark: ['m19 21-7-4-7 4V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v16z'],
      calendar: ['M8 2v4', 'M16 2v4', 'M3 10h18',
                 'M3 4h18a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2z'],
      check: ['M20 6 9 17l-5-5'],
      check_check: ['M18 6 7 17l-5-5', 'm22 10-7.5 7.5L13 16'],
      chevron_down: ['m6 9 6 6 6-6'],
      chevron_right: ['m9 18 6-6-6-6'],
      chevron_up: ['m18 15-6-6-6 6'],
      circle_check: ['M22 12a10 10 0 1 1-20 0 10 10 0 0 1 20 0', 'm9 12 2 2 4-4'],
      circle_pause: ['M22 12a10 10 0 1 1-20 0 10 10 0 0 1 20 0', 'M10 15V9', 'M14 15V9'],
      clock: ['M22 12a10 10 0 1 1-20 0 10 10 0 0 1 20 0', 'M12 6v6l4 2'],
      coffee: ['M8 6.4c0-1.5 1.6-2.6 4-2.6s4 1.1 4 2.6',
               'M6.2 6.4h11.6',
               'M7.3 6.4 8.7 18.5a1.6 1.6 0 0 0 1.6 1.4h3.4a1.6 1.6 0 0 0 1.6-1.4l1.4-12.1',
               'M7.8 10.6h8.4'],
      download: ['M12 15V3', 'M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4', 'm7 10 5 5 5-5'],
      ellipsis_vertical: ['M12 13a1 1 0 1 0 0-2 1 1 0 0 0 0 2', 'M12 6a1 1 0 1 0 0-2 1 1 0 0 0 0 2',
                          'M12 20a1 1 0 1 0 0-2 1 1 0 0 0 0 2'],
      external_link: ['M15 3h6v6', 'M10 14 21 3', 'M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6'],
      eye: ['M2.062 12.348a1 1 0 0 1 0-.696 10.75 10.75 0 0 1 19.876 0 1 1 0 0 1 0 .696 10.75 10.75 0 0 1-19.876 0',
            'M15 12a3 3 0 1 1-6 0 3 3 0 0 1 6 0'],
      globe: ['M22 12a10 10 0 1 1-20 0 10 10 0 0 1 20 0', 'M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20',
              'M2 12h20'],
      heart: ['M19 14c1.49-1.46 3-3.21 3-5.5A5.5 5.5 0 0 0 16.5 3c-1.76 0-3 .5-4.5 2-1.5-1.5-2.74-2-4.5-2' \
              'A5.5 5.5 0 0 0 2 8.5c0 2.3 1.5 4.05 3 5.5l7 7Z'],
      hash: ['M4 9h16', 'M4 15h16', 'M10 3 8 21', 'M16 3l-2 18'],
      info: ['M22 12a10 10 0 1 1-20 0 10 10 0 0 1 20 0', 'M12 16v-4', 'M12 8h.01'],
      library: ['m16 6 4 14', 'M12 6v14', 'M8 8v12', 'M4 4v16'],
      list: ['M3 12h.01', 'M3 18h.01', 'M3 6h.01', 'M8 12h13', 'M8 18h13', 'M8 6h13'],
      lock: ['M5 11h14a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-7a2 2 0 0 1 2-2', 'M7 11V7a5 5 0 0 1 10 0v4'],
      log_in: ['m10 17 5-5-5-5', 'M15 12H3', 'M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4'],
      pencil: ['M21.174 6.812a1 1 0 0 0-3.986-3.987L3.842 16.174a2 2 0 0 0-.5.83l-1.321 4.352a.5.5 0 0 0 ' \
               '.623.622l4.353-1.32a2 2 0 0 0 .83-.497z',
               'm15 5 4 4'],
      plus: ['M5 12h14', 'M12 5v14'],
      send: ['M14.536 21.686a.5.5 0 0 0 .937-.024l6.5-19a.496.496 0 0 0-.635-.635l-19 6.5a.5.5 0 0 0-.024.937' \
             'l7.93 3.18a2 2 0 0 1 1.112 1.11z',
             'm21.854 2.147-10.94 10.939'],
      share: ['M4 12v8a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-8', 'm16 6-4-4-4 4', 'M12 2v13'],

      sliders: ['M21 4h-7', 'M10 4H3', 'M21 12h-9', 'M8 12H3', 'M21 20h-5', 'M12 20H3',
                'M14 2v4', 'M8 10v4', 'M16 18v4'],
      star: ['M11.525 2.295a.53.53 0 0 1 .95 0l2.31 4.679a2.123 2.123 0 0 0 1.595 1.16l5.166.756a.53.53 0 0 1 ' \
             '.294.904l-3.736 3.638a2.123 2.123 0 0 0-.611 1.878l.882 5.14a.53.53 0 0 1-.771.56l-4.618-2.428' \
             'a2.122 2.122 0 0 0-1.973 0L6.396 21.01a.53.53 0 0 1-.77-.56l.881-5.139a2.122 2.122 0 0 0-.611-1.879' \
             'L2.16 9.795a.53.53 0 0 1 .294-.906l5.165-.755a2.122 2.122 0 0 0 1.597-1.16z'],
      trash: ['M3 6h18', 'M19 6v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6', 'M8 6V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2'],
      undo: ['M9 14 4 9l5-5', 'M4 9h10.5a5.5 5.5 0 0 1 5.5 5.5a5.5 5.5 0 0 1-5.5 5.5H11'],
      x: ['M18 6 6 18', 'm6 6 12 12']
    }.freeze

    # Handdrawn Icons (CC BY — Hand-Drawn Goods via SVG Repo). Credit: pages#about #credits.
    # Assets: app/assets/images/nav/*.svg
    NAVBAR_ICON_NAMES = %i[book calendar library].freeze

    def stroke_icon(name, classes = 'size-4 shrink-0')
      tag.svg(class: classes, viewBox: '0 0 24 24', fill: 'none', stroke: 'currentColor', 'stroke-width': 2,
              'stroke-linecap': 'round', 'stroke-linejoin': 'round', aria: { hidden: true }) do
        safe_join(STROKE_ICON_PATHS.fetch(name).map { |d| tag.path(d:) })
      end
    end

    def navbar_icon(name, classes = 'h-4 w-4 shrink-0')
      raise ArgumentError, "unknown navbar icon: #{name}" unless NAVBAR_ICON_NAMES.include?(name)

      svg, path = navbar_icon_nodes(name)
      tag.svg(class: classes, viewBox: svg['viewBox'], fill: 'currentColor', aria: { hidden: true }) do
        tag.path(**navbar_icon_path_attrs(path))
      end
    end

    private

    def navbar_icon_nodes(name)
      doc = Nokogiri::XML(Rails.root.join('app/assets/images/nav', "#{name}.svg").read)
      [doc.at_css('svg'), doc.at_css('path')]
    end

    def navbar_icon_path_attrs(path)
      attrs = { d: path['d'], transform: path['transform'] }
      attrs[:'fill-rule'] = path['fill-rule'] if path['fill-rule'].present?
      attrs
    end
  end
end
