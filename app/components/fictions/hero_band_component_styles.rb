# frozen_string_literal: true

module Fictions
  # Clean, airy editorial hero for Fictions::HeroBandComponent.
  module HeroBandComponentStyles
    ROOT = 'relative z-20 isolate text-fg has-[[role=dialog]:not([hidden])]:z-40'
    BACKDROP = 'pointer-events-none absolute inset-0 overflow-hidden'
    BACKDROP_IMAGE = 'absolute inset-0 size-full scale-125 object-cover object-[30%_25%] ' \
                     'opacity-25 blur-3xl saturate-150 dark:opacity-20 ' \
                     '[mask-image:radial-gradient(ellipse_75%_85%_at_25%_35%,black_0%,transparent_75%)]'
    AMBIENT_GLOW = 'pointer-events-none absolute -top-24 left-1/4 h-[26rem] w-[38rem] -translate-x-1/2 ' \
                   'rounded-full bg-amber-500/12 blur-3xl dark:bg-amber-400/10'
    CONTAINER = 'relative mx-auto flex max-w-screen-xl flex-col gap-5 px-4 pt-6 pb-10 ' \
                'md:gap-7 md:pt-12 md:pb-16 2xl:px-0'

    GRID = [
      'grid grid-cols-[7.75rem_minmax(0,1fr)] grid-rows-[auto_1fr] gap-x-5',
      'md:grid-cols-[13.5rem_minmax(0,1fr)] md:grid-rows-[1fr_repeat(5,auto)_1fr] md:gap-x-12',
      'lg:grid-cols-[17.5rem_minmax(0,1fr)] lg:gap-x-14'
    ].join(' ').freeze

    COVER_WRAP = 'relative col-start-1 row-span-2 row-start-1 self-start md:row-span-7 md:self-center'
    COVER_GLOW = 'pointer-events-none absolute -inset-3 -z-10 bg-amber-500/20 blur-2xl dark:bg-amber-400/20'
    COVER_CELL = 'tactile-book relative overflow-hidden rounded-none bg-surface-strong shadow-2xl'
    COVER_IMAGE = 'aspect-[2/3] w-full object-cover'
    COVER_PLACEHOLDER = 'aspect-[2/3] w-full bg-surface-strong'

    TAGS_CELL = 'col-start-2 row-start-1 flex flex-wrap items-center gap-2 self-start md:row-start-2'
    STATUS_TAG = 'inline-flex items-center text-[11px]/4 font-semibold uppercase tracking-[0.18em] text-fg-brand'
    LICENSED_TAG = 'inline-flex items-center gap-1.5 text-[11px]/4 font-semibold uppercase tracking-[0.18em] ' \
                   'text-fg-brand'

    TITLE_CELL = 'col-span-2 row-start-3 mt-5 flex flex-col gap-2 ' \
                 'md:col-span-1 md:col-start-2 md:row-start-3 md:mt-2'
    TITLE = 'hub-hero-title text-2xl/tight font-normal tracking-tighter text-balance text-fg ' \
            'md:text-4xl/tight lg:text-[3.25rem]/none'
    ORIGINAL_TITLE = 'line-clamp-2 text-xs/5 text-fg-muted md:text-sm/6'

    # Two labelled blocks (author, translation) instead of one run-on sentence.
    CREDITS_CELL = [
      'col-span-2 row-start-4 mt-4 flex flex-wrap gap-x-8 gap-y-3',
      'md:col-span-1 md:col-start-2 md:row-start-4 md:mt-4'
    ].join(' ').freeze
    CREDIT_ITEM = 'flex min-w-0 flex-col gap-1'
    CREDIT_LABEL = 'text-[10px]/4 font-semibold uppercase tracking-[0.16em] text-fg-brand'
    CREDIT_LINK = 'text-sm/6 font-medium text-fg underline decoration-brand/40 underline-offset-4 ' \
                  'transition-colors hover:text-fg-brand hover:decoration-brand'

    STATS_CELL = [
      'col-start-2 row-start-2 mt-3 flex flex-wrap items-center gap-x-2.5 gap-y-1.5 self-start',
      'md:row-start-5 md:mt-5'
    ].join(' ').freeze
    STAT = 'inline-flex items-center gap-2.5 text-[11px]/5 font-medium uppercase tracking-[0.12em] ' \
           'text-fg-muted tabular-nums'
    STAT_VALUE = 'font-semibold text-fg'
    STAT_TEXT = 'min-w-0'

    ACTIONS_CELL = 'col-span-2 row-start-5 mt-5 md:col-span-1 md:col-start-2 md:row-start-6 md:mt-6'
  end
end
