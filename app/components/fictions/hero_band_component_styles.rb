# frozen_string_literal: true

module Fictions
  # Clean, airy editorial hero for Fictions::HeroBandComponent.
  module HeroBandComponentStyles
    ROOT = 'relative z-20 isolate text-fg has-[[role=dialog]:not([hidden])]:z-40'
    CONTAINER = 'relative mx-auto flex max-w-screen-xl flex-col gap-3 px-4 pt-4 pb-6 ' \
                'md:gap-7 md:pt-12 md:pb-16 2xl:px-0'

    GRID = [
      'grid grid-cols-1 gap-y-3 max-md:contents',
      'md:grid-cols-[13.5rem_minmax(0,1fr)] md:grid-rows-[1fr_repeat(5,auto)_1fr] md:gap-x-12 md:gap-y-0',
      'lg:grid-cols-[17.5rem_minmax(0,1fr)] lg:gap-x-14'
    ].join(' ').freeze

    COVER_WRAP = 'relative mx-auto w-48 max-md:order-first md:col-start-1 md:row-span-7 md:row-start-1 ' \
                 'md:mx-0 md:w-full md:self-center'
    COVER_CELL = 'relative overflow-hidden rounded-none bg-surface-strong'
    COVER_IMAGE = 'aspect-[3/4] w-full object-cover'
    COVER_PLACEHOLDER = 'aspect-[3/4] w-full bg-surface-strong'

    TAGS_CELL = 'flex flex-wrap items-center gap-2 max-md:justify-center md:col-start-2 md:row-start-2 md:self-start'
    STATUS_TAG = 'inline-flex items-center text-[11px]/4 font-semibold uppercase tracking-[0.18em] text-fg-brand'
    LICENSED_TAG = 'inline-flex items-center gap-1.5 text-[11px]/4 font-semibold uppercase tracking-[0.18em] ' \
                   'text-fg-brand'

    TITLE_CELL = 'flex flex-col gap-1 max-md:items-center max-md:text-center ' \
                 'md:col-start-2 md:row-start-3 md:mt-2 md:gap-2'
    TITLE = 'hub-hero-title text-2xl/tight font-normal tracking-tighter text-balance text-fg ' \
            'md:text-4xl/tight lg:text-[3.25rem]/none'
    ORIGINAL_TITLE = 'line-clamp-2 text-xs/5 text-fg-muted md:text-sm/6'
    GENRE_ROW = 'mt-1 flex flex-wrap items-center gap-x-2 gap-y-1 max-md:justify-center'
    GENRE_LINK = 'text-xs/5 font-medium text-fg-muted transition-colors hover:text-fg-brand'
    GENRE_LINK_ADULT = 'token-raw text-xs/5 font-medium text-rose-300 transition-colors hover:text-rose-200'

    # Two labelled blocks (author, translation) instead of one run-on sentence.
    CREDITS_CELL = [
      'flex flex-wrap gap-x-3 gap-y-1 max-md:justify-center max-md:text-center',
      'md:col-start-2 md:row-start-4 md:mt-4 md:gap-x-8 md:gap-y-3'
    ].join(' ').freeze
    CREDIT_ITEM = 'flex min-w-0 flex-col gap-1 max-md:flex-row max-md:items-baseline max-md:gap-1.5'
    CREDIT_LABEL = 'text-[10px]/4 font-semibold uppercase tracking-[0.16em] text-fg-brand max-md:sr-only'
    CREDIT_LINK = 'text-sm/6 font-medium text-fg underline decoration-brand/40 underline-offset-4 ' \
                  'transition-colors hover:text-fg-brand hover:decoration-brand'

    STATS_CELL = 'max-md:text-center md:col-start-2 md:row-start-5 md:mt-5'
    STATS_ROW = 'flex flex-wrap items-center gap-x-1.5 gap-y-1 max-md:justify-center md:gap-x-2.5 md:gap-y-1.5'
    STAT = 'inline-flex items-center gap-1.5 text-xs/5 font-medium text-fg-muted tabular-nums ' \
           'md:gap-2.5 md:text-[11px]/5 md:uppercase md:tracking-[0.12em]'
    STAT_VALUE = 'font-semibold text-fg'
    STAT_TEXT = 'min-w-0'
    STAT_HINT_BUTTON = 'ml-px -translate-y-0.5 text-[9px] font-semibold leading-none text-fg-subtle ' \
                       'transition-colors hover:text-fg-brand focus:outline-none focus-visible:ring-2 ' \
                       'focus-visible:ring-brand'
    STATS_HINT = 'absolute left-1/2 top-full z-30 mt-1.5 w-56 -translate-x-1/2 border border-line-strong/80 ' \
                 'bg-surface/95 px-2.5 py-2 text-left text-[11px]/4 font-normal normal-case tracking-normal ' \
                 'text-fg-secondary shadow-lg backdrop-blur-sm'

    ACTIONS_CELL = 'md:col-start-2 md:row-start-6 md:mt-6'
  end
end
