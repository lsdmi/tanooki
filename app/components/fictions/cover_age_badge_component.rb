# frozen_string_literal: true

module Fictions
  # 16+ / 18+ mark drawn as the bare age icon (svgrepo age-16 / age-18), no text chip.
  #
  # - `placement: :corner_right` (default) / `:corner_left` pin it to a corner of a `relative` wrapper. Icons sit on a
  #   faint dark disc so they read on any cover: red for 18+, orange for 16+.
  # - `placement: :inline` is for rows on the page background (bookshelves hub): same hues, darker in light mode.
  #
  # Pass a `fiction` (its own rating) or a `rating` key ('sixteen' / 'eighteen', e.g. a shelf's max rating).
  # Editorial hero chips (Fictions::ShowcaseSlideOverlayComponent) keep their own tag row.
  class CoverAgeBadgeComponent < ViewComponent::Base
    CORNER_CLASS = 'pointer-events-none absolute z-10 flex items-center justify-center rounded-full bg-black/20 ' \
                   'drop-shadow-[0_1px_2px_rgb(0_0_0/0.6)]'
    RIBBON_CLASS = 'pointer-events-none absolute top-0 z-10 rounded-none font-semibold tabular-nums text-white ' \
                   'border-x border-b border-white/25 shadow-md'
    INLINE_CLASS = 'inline-flex shrink-0 items-center justify-center'
    SIZES = {
      sm: { corner: 'top-1 right-1 p-0.5', icon: 'size-4',
            ribbon: 'right-2 px-2 py-1 text-[11px] leading-none' },
      md: { corner: 'top-1 right-1 p-0.5', icon: 'size-5', ribbon: 'right-3 px-2.5 py-1 text-xs' },
      lg: { corner: 'top-1.5 right-1.5 p-1 md:top-3 md:right-3', icon: 'size-8 md:size-9',
            ribbon: 'right-3 px-2.5 py-1 text-xs' }
    }.freeze
    RIBBON_COLOURS = {
      'eighteen' => 'token-raw bg-gradient-to-b from-rose-600/80 to-rose-800/85',
      'sixteen' => 'token-raw bg-gradient-to-b from-amber-600/80 to-amber-800/85'
    }.freeze
    CORNER_COLOURS = {
      'eighteen' => 'text-red-500',
      'sixteen' => 'text-orange-400'
    }.freeze
    INLINE_COLOURS = {
      'eighteen' => 'text-red-600 dark:text-red-400',
      'sixteen' => 'text-orange-600 dark:text-orange-400'
    }.freeze
    ICONS = {
      'eighteen' => Rails.root.join('app/assets/images/age/age-18.svg').read.freeze,
      'sixteen' => Rails.root.join('app/assets/images/age/age-16.svg').read.freeze
    }.freeze
    LABELS = {
      'eighteen' => FictionContentRating::EIGHTEEN_LABEL,
      'sixteen' => FictionContentRating::SIXTEEN_LABEL
    }.freeze

    # decorative: for covers that are themselves hidden from assistive tech (stacks), so the mark is not announced.
    def initialize(fiction: nil, rating: nil, size: :md, placement: :corner_right, **options)
      super()
      @rating = (rating || fiction&.content_rating)&.to_s
      @size = size
      @placement = placement
      @decorative = options.fetch(:decorative, false)
      @variant = options.fetch(:variant, :icon)
    end

    def render?
      ICONS.key?(rating)
    end

    private

    attr_reader :rating, :size, :placement, :decorative, :variant

    def ribbon?
      variant == :ribbon
    end

    def box_class
      return [INLINE_CLASS, INLINE_COLOURS.fetch(rating)].join(' ') if placement == :inline
      return ribbon_box_class if ribbon?

      corner = SIZES.fetch(size)[:corner]
      corner = corner.gsub('right', 'left') if placement == :corner_left
      [CORNER_CLASS, CORNER_COLOURS.fetch(rating), corner].join(' ')
    end

    def ribbon_box_class
      pos = SIZES.fetch(size)[:ribbon]
      pos = pos.gsub('right', 'left') if placement == :corner_left
      [RIBBON_CLASS, RIBBON_COLOURS.fetch(rating), pos].join(' ')
    end

    def label
      LABELS.fetch(rating)
    end

    def a11y
      return { aria: { hidden: true } } if decorative
      return {} if ribbon?

      { role: 'img', aria: { label: label } }
    end

    # The icon takes its colour from the text colour (`currentColor`).
    def icon_markup
      svg = ICONS.fetch(rating)
                 .sub('<svg ', %(<svg class="#{SIZES.fetch(size)[:icon]}" aria-hidden="true" focusable="false" ))
      # Trusted: a bundled SVG constant read at boot, never user input.
      ActiveSupport::SafeBuffer.new(svg)
    end
  end
end
