# frozen_string_literal: true

module Fictions
  # 16+ / 18+ ribbon on a cover.
  #
  # `placement: :corner_right` (default) / `:corner_left` pin the ribbon to a corner of a `relative` wrapper.
  # Pass a `fiction` (its own rating) or a `rating` key ('sixteen' / 'eighteen', e.g. a shelf's max rating).
  # Editorial hero chips (Fictions::ShowcaseSlideOverlayComponent) keep their own tag row.
  class CoverAgeBadgeComponent < ViewComponent::Base
    RIBBON_CLASS = 'pointer-events-none absolute top-0 z-10 rounded-none font-semibold tabular-nums text-white ' \
                   'border-x border-b border-white/25 shadow-md'
    SIZES = {
      sm: 'right-2 px-2 py-1 text-[11px] leading-none',
      md: 'right-3 px-2.5 py-1 text-xs',
      lg: 'right-3 px-2.5 py-1 text-xs'
    }.freeze
    RIBBON_COLOURS = {
      'eighteen' => 'token-raw bg-gradient-to-b from-rose-600/80 to-rose-800/85',
      'sixteen' => 'token-raw bg-gradient-to-b from-amber-600/80 to-amber-800/85'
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
    end

    def render?
      LABELS.key?(rating)
    end

    private

    attr_reader :rating, :size, :placement, :decorative

    def box_class
      pos = SIZES.fetch(size)
      pos = pos.gsub('right', 'left') if placement == :corner_left
      [RIBBON_CLASS, RIBBON_COLOURS.fetch(rating), pos].join(' ')
    end

    def label
      LABELS.fetch(rating)
    end

    def a11y
      return { aria: { hidden: true } } if decorative

      {}
    end
  end
end
