# frozen_string_literal: true

module Fictions
  # Home-hero-aligned showcase overlay: left-aligned display type, dark scrim contrast, sharp B/W CTAs.
  module ShowcaseSlideOverlayComponentStyles
    def wrapper_classes
      [
        'pointer-events-none absolute inset-0 z-[2] flex items-center justify-between gap-8 lg:gap-12',
        'pt-8 pb-14 md:pt-8 md:pb-28',
        rail? ? 'mx-auto w-full max-w-[1300px] px-6 sm:px-8 lg:px-10 xl:px-6' : 'w-full px-6'
      ].join(' ')
    end

    def stack_classes
      'pointer-events-auto flex w-full max-w-xl flex-col items-start gap-2.5 text-left lg:max-w-2xl md:gap-3.5'
    end

    def tag_list_classes
      'mb-0 justify-start'
    end

    def title_classes
      'display-heading text-balance text-[1.75rem] font-normal leading-[1.06] tracking-tighter text-white ' \
        'sm:text-3xl md:text-[2.35rem] lg:text-[2.75rem] xl:text-[3.25rem] line-clamp-3'
    end

    def title_link_classes
      'transition-opacity duration-200 hover:opacity-85'
    end

    def title_accent_classes
      'inline-block bg-gradient-to-b from-amber-200 via-amber-300 to-yellow-400 bg-clip-text ' \
        'pb-[0.06em] pr-[0.06em] font-medium text-transparent [text-shadow:none] ' \
        '[filter:drop-shadow(0_2px_14px_rgb(251_191_36/0.35))]'
    end

    def description_classes
      'max-w-xl border-l-2 border-amber-300/60 pl-3.5 text-pretty text-sm leading-relaxed text-white/85 ' \
        'drop-shadow-[0_1px_8px_rgb(0_0_0/0.85)] line-clamp-3 sm:line-clamp-none sm:text-[0.9375rem]'
    end

    def metadata_classes
      base = 'flex flex-wrap items-center gap-2.5 text-xs sm:text-sm'

      case layout
      when :mobile_minimal then 'hidden'
      when :full then base
      else "max-sm:hidden #{base}"
      end
    end

    def meta_rating_classes
      'inline-flex items-center gap-1 font-semibold text-amber-300 drop-shadow-[0_1px_6px_rgb(0_0_0/0.8)]'
    end

    def meta_muted_classes
      'inline-flex min-w-0 items-center gap-1 text-white/75 drop-shadow-[0_1px_6px_rgb(0_0_0/0.8)]'
    end

    def read_link_classes
      'group/hero-cta inline-flex items-center gap-2 bg-white px-5 py-2.5 text-xs font-semibold uppercase ' \
        'tracking-[0.12em] text-black transition-colors duration-150 hover:bg-white/85 ' \
        'focus:outline-none focus-visible:ring-2 focus-visible:ring-white/80 sm:px-6 sm:py-3'
    end

    def details_link_classes
      'inline-flex items-center gap-2 border border-l-0 border-white/70 bg-black/25 px-5 py-2.5 text-xs ' \
        'font-semibold uppercase tracking-[0.12em] text-white backdrop-blur-[2px] transition-colors ' \
        'duration-150 hover:bg-white/15 focus:outline-none focus-visible:ring-2 focus-visible:ring-white/80 ' \
        'sm:px-6 sm:py-3'
    end
  end
end
