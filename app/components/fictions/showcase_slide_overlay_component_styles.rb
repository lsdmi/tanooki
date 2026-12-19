# frozen_string_literal: true

module Fictions
  # Compact catalog showcase: cover card plus editorial copy.
  module ShowcaseSlideOverlayComponentStyles
    def wrapper_classes
      if rail?
        'relative mx-auto w-full max-w-[1300px] px-6 py-1 sm:px-8 sm:py-2 lg:px-10 xl:px-6'
      else
        'relative w-full py-0.5 sm:py-1'
      end
    end

    def layout_classes
      'flex w-full flex-col items-center gap-5 sm:flex-row-reverse sm:items-center ' \
        'sm:justify-between sm:gap-8 lg:gap-10'
    end

    def cover_link_classes
      'group/cover relative block aspect-[2/3] w-36 shrink-0 overflow-hidden rounded-none ' \
        'bg-surface-strong hover:brightness-105 focus:outline-none ' \
        'focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-brand sm:w-48 lg:w-64'
    end

    def stack_classes
      'relative z-10 flex min-w-0 w-full flex-col items-center text-center ' \
        'sm:max-w-2xl sm:flex-1 sm:items-start sm:text-left lg:max-w-3xl'
    end

    def title_classes
      [
        'hub-hero-title min-w-0 break-words pb-1 font-medium tracking-tighter text-fg line-clamp-3',
        title_size_classes
      ].join(' ')
    end

    def title_size_classes
      case title_length_bucket
      when :short
        'text-[1.75rem] leading-tight sm:text-4xl lg:text-5xl'
      when :medium
        'text-[1.625rem] leading-tight sm:text-4xl lg:text-[2.75rem]'
      else
        'text-[1.45rem] leading-tight sm:text-[2rem] lg:text-4xl'
      end
    end

    def title_accent_classes
      'inline-block bg-gradient-to-b from-amber-500 to-amber-700 bg-clip-text pb-[0.08em] pr-[0.1em] ' \
        'font-medium text-transparent [text-shadow:none] dark:from-amber-300 dark:to-amber-500'
    end

    def title_link_classes
      'transition-opacity duration-200 hover:opacity-85'
    end

    def author_classes
      'mt-2 max-w-3xl truncate text-sm text-fg'
    end

    def details_classes
      'mt-2 flex flex-wrap items-center justify-center gap-x-2 gap-y-1 ' \
        'text-[11px] tracking-wide text-fg-muted sm:justify-start sm:text-xs'
    end

    def genre_link_classes
      'text-fg-secondary transition-colors hover:text-fg-brand'
    end

    def description_classes
      'mt-3.5 max-w-2xl text-pretty text-sm leading-6 text-fg line-clamp-2 sm:text-[0.975rem] sm:leading-7'
    end

    def actions_classes
      'mt-3 flex flex-col items-center gap-1 sm:items-start'
    end

    def action_row_classes
      'flex flex-wrap items-center justify-center gap-x-4 gap-y-3 sm:justify-start'
    end

    def meta_rating_classes
      'inline-flex items-center gap-1 font-medium text-fg'
    end

    def about_link_classes
      'inline-flex items-center text-sm leading-5 text-fg-secondary underline-offset-4 ' \
        'transition-colors hover:text-fg-brand hover:underline'
    end

    def another_link_classes
      'inline-flex appearance-none items-center bg-transparent p-0 text-sm leading-5 text-fg-secondary ' \
        'underline-offset-4 transition-colors hover:text-fg-brand hover:underline focus:outline-none ' \
        'focus-visible:ring-2 focus-visible:ring-brand'
    end

    def continue_note_classes
      'text-xs text-fg-secondary'
    end

    def read_link_classes
      'group/hero-cta inline-flex items-center gap-2 bg-brand px-5 py-2.5 text-xs font-semibold uppercase ' \
        'tracking-[0.12em] text-fg-on-brand transition-colors duration-150 hover:bg-brand-hover ' \
        'focus:outline-none focus-visible:ring-2 focus-visible:ring-brand sm:px-6 sm:py-3'
    end
  end
end
