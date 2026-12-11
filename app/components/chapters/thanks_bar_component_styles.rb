# frozen_string_literal: true

module Chapters
  # Editorial styling for the chapter-end thanks block: short book divider, flat typography, sharp pill.
  # The pill classes are also swapped client-side by chapter_thanks_controller.js, so they stay here.
  module ThanksBarComponentStyles
    ROOT = [
      'chapter-thanks-bar mx-auto flex w-full max-w-[1216px] flex-col items-center gap-2.5',
      'px-4 pt-6 pb-2 text-center'
    ].join(' ').freeze

    TITLE = 'sr-only'
    CREDIT = 'text-xs/5 text-fg-muted'
    STATUS = 'text-xs/5 text-fg-secondary'
    SUPPORT = 'text-xs/5 text-fg-muted'
    LINK = 'font-medium text-fg-brand underline decoration-amber-500/60 underline-offset-4 ' \
           'hover:text-fg-brand-hover'
    SUPPORT_LINK = LINK
    GUEST = 'text-xs/5 text-fg-secondary'
    GUEST_LINK = LINK
    OWNER_COUNT = 'inline-flex items-center gap-1.5 text-sm font-medium text-fg'
    OWNER_KICKER = 'text-[10px] font-medium uppercase tracking-[0.14em] text-fg-muted'
    OWNER_LINE = 'inline-flex flex-wrap items-center justify-center gap-x-2 gap-y-1 text-sm text-fg'

    PILL = [
      'inline-flex h-9 items-center gap-2 rounded-none border px-4 text-[11px] font-medium uppercase tracking-[0.12em]',
      'transition-colors duration-200 focus:outline-none',
      'focus-visible:ring-2 focus-visible:ring-offset-2 focus-visible:ring-offset-page',
      'disabled:pointer-events-none disabled:opacity-50'
    ].join(' ').freeze

    PILL_IDLE = [
      PILL,
      'border-line/80 bg-transparent text-fg',
      'hover:border-amber-500/60 hover:text-fg-brand focus-visible:ring-fg-subtle/80'
    ].join(' ').freeze

    PILL_THANKED = [
      PILL,
      'border-amber-600 bg-amber-400/15 text-fg-brand',
      'hover:bg-amber-400/20 focus-visible:ring-amber-500'
    ].join(' ').freeze

    HEART = 'size-3.5 shrink-0'
    HEART_THANKED = 'size-3.5 shrink-0'
    DIVIDER = 'text-fg-subtle/60'
  end
end
