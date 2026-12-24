# frozen_string_literal: true

module Pokemons
  # Lucide strokes used on the Studio Pokémon HUD. Paths live here so views stay free of inline SVG.
  class IconComponent < ViewComponent::Base
    STROKE = {
      stroke: 'currentColor', 'stroke-width': 2, 'stroke-linecap': 'round', 'stroke-linejoin': 'round'
    }.freeze

    PATHS = {
      trophy: [
        'M6 9H4.5a2.5 2.5 0 0 1 0-5H6', 'M18 9h1.5a2.5 2.5 0 0 0 0-5H18', 'M4 22h16',
        'M10 14.66V17c0 .55-.47.98-.97 1.21C7.85 18.75 7 20.24 7 22',
        'M14 14.66V17c0 .55.47.98.97 1.21C16.15 18.75 17 20.24 17 22', 'M18 2H6v7a6 6 0 0 0 12 0V2Z'
      ],
      shield_x: [
        'M20 13c0 5-3.5 7.5-7.66 8.95a1 1 0 0 1-.67-.01C7.5 20.5 4 18 4 13V6a1 1 0 0 1 1-1c2 0 4.5-1.2 ' \
        '6.24-2.72a1.17 1.17 0 0 1 1.52 0C14.51 3.81 17 5 19 5a1 1 0 0 1 1 1z',
        'm14.5 9.5-5 5', 'm9.5 9.5 5 5'
      ],
      binoculars: [
        'M10 10h4',
        'M19 7V4a1 1 0 0 0-1-1h-2a1 1 0 0 0-1 1v3',
        'M20 21a2 2 0 0 0 2-2v-3.851c0-1.39-2-2.962-2-4.829V8a1 1 0 0 0-1-1h-4a1 1 0 0 0-1 1v11a2 2 0 0 0 2 2z',
        'M22 16H2',
        'M4 21a2 2 0 0 1-2-2v-3.851c0-1.39 2-2.962 2-4.829V8a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v11a2 2 0 0 1-2 2z',
        'M9 7V4a1 1 0 0 0-1-1H6a1 1 0 0 0-1 1v3'
      ],
      external_link: [
        'M15 3h6v6',
        'M10 14 21 3',
        'M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6'
      ]
    }.freeze

    def initialize(name, size: 'size-3.5')
      super()
      @name = name.to_sym
      @size = size
      raise ArgumentError, "unknown icon: #{@name}" unless PATHS.key?(@name)
    end

    def call
      tag.svg(safe_join(PATHS.fetch(name).map { |d| tag.path(d:) }),
              class: "#{size} shrink-0", viewBox: '0 0 24 24', width: pixel_size, height: pixel_size,
              fill: 'none', aria: { hidden: true }, **STROKE)
    end

    private

    attr_reader :name, :size

    def pixel_size
      (size[/\d+(?:\.\d+)?/].to_f * 4).round
    end
  end
end
