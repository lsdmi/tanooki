# frozen_string_literal: true

module Ui
  # Centered editorial page header: watermark, kicker, display heading with a gradient accent word, and lede content.
  # `variant: :catalog` is the wide catalog header (index pages with a large watermark and a `max-w-2xl` column).
  class PageHeroComponent < ViewComponent::Base
    VARIANTS = %i[default catalog quiet].freeze

    def initialize(kicker:, title:, accent: nil, watermark: nil, variant: :default)
      super()
      raise ArgumentError, "unknown variant: #{variant.inspect}" unless VARIANTS.include?(variant)

      @kicker = kicker
      @title = title
      @accent = accent
      @watermark = watermark
      @variant = variant
    end

    private

    attr_reader :kicker, :title, :accent, :watermark, :variant

    def catalog?
      variant == :catalog
    end

    def quiet?
      variant == :quiet
    end

    def header_class
      return 'relative mb-4 text-center md:mb-5' if quiet?

      catalog? ? 'relative mb-8 text-center sm:mb-10' : 'relative mb-10 text-center sm:mb-12'
    end

    def watermark_class
      base = 'pointer-events-none absolute inset-x-0 z-0 select-none text-center font-normal leading-none'
      if catalog?
        class_names(base,
                    '-top-4 text-[4rem] tracking-tight text-fg/[0.05] sm:-top-7 sm:text-[7.5rem] lg:text-[9.5rem]')
      else
        class_names(base, '-top-6 text-[4.5rem] text-fg/[0.06] sm:-top-8 sm:text-[9rem]')
      end
    end

    def title_class
      if quiet?
        'hub-hero-title min-w-0 text-2xl font-normal leading-tight tracking-tighter text-fg md:text-4xl'
      elsif catalog?
        'min-w-0 break-words text-[2rem] font-normal leading-none tracking-tighter text-fg sm:text-5xl lg:text-6xl'
      else
        'hub-hero-title min-w-0 text-[2rem] font-normal leading-none tracking-tighter text-fg sm:text-5xl'
      end
    end

    def inner_class
      catalog? ? 'mx-auto min-w-0 max-w-2xl' : 'flex flex-col items-center'
    end
  end
end
