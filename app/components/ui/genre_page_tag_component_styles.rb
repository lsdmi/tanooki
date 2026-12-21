# frozen_string_literal: true

module Ui
  # Tailwind class strings for Ui::GenrePageTagComponent variants.
  module GenrePageTagComponentStyles
    RANK_FEATURED_CLASSES = [
      'absolute left-2 top-2 z-10 flex h-7 min-w-[1.75rem] items-center justify-center',
      'token-raw rounded-lg border border-slate-300/45 bg-slate-900/55 px-2 text-sm font-medium text-white',
      'shadow-sm backdrop-blur-[2px] pointer-events-none'
    ].join(' ').freeze

    RANK_THUMB_CLASSES = [
      'absolute left-2 top-2 z-10 flex h-6 min-w-[1.5rem] items-center justify-center',
      'token-raw rounded-lg border border-slate-400/50 bg-slate-900/55 px-1.5 text-xs font-medium text-white shadow-sm',
      'backdrop-blur-[2px] pointer-events-none'
    ].join(' ').freeze

    STAT_VIEWS_CLASSES = [
      'inline-flex h-4 min-w-0 max-w-[58%] items-center gap-1 rounded-lg bg-black/50 px-2',
      'text-[10px] font-medium leading-none text-white backdrop-blur-[2px] ring-1 ring-white/20',
      'transition-opacity duration-300 group-hover:opacity-95'
    ].join(' ').freeze

    STAT_RATING_CLASSES = [
      'inline-flex h-4 shrink-0 items-center gap-0.5 rounded-lg bg-black/50 px-2',
      'text-[9px] font-medium leading-none text-amber-200 backdrop-blur-[2px] ring-1 ring-white/20',
      'transition-opacity duration-300 group-hover:opacity-95'
    ].join(' ').freeze

    CHAPTERS_CLASSES = [
      'token-raw shrink-0 rounded-lg border border-slate-500 bg-slate-700/80 px-1.5 py-0.5',
      'token-raw text-xs font-medium tabular-nums text-slate-200'
    ].join(' ').freeze

    STATUS_CLASSES = [
      'token-raw shrink-0 rounded-lg border border-slate-500 bg-slate-800/60 px-1.5 py-0.5',
      'token-raw text-xs font-medium text-slate-300'
    ].join(' ').freeze

    GENRE_CLASSES = [
      'token-raw inline-flex items-center rounded-lg border border-slate-500/45 bg-slate-800/85 px-3 py-1',
      'token-raw text-xs font-medium text-slate-200',
      'token-raw transition-colors hover:border-slate-400/55 hover:bg-slate-700/90 hover:text-white',
      'token-raw focus:outline-none focus-visible:ring-2 focus-visible:ring-slate-400 focus-visible:ring-offset-2',
      'focus-visible:ring-offset-[#0f252c]'
    ].join(' ').freeze

    ADULT_CLASSES = [
      'token-raw inline-flex items-center gap-1 rounded-lg border border-rose-400/50 bg-rose-500/15 px-3 py-1',
      'token-raw text-xs font-medium text-rose-300 transition-colors',
      'token-raw hover:border-rose-400/70 hover:bg-rose-500/25 hover:text-rose-200',
      'token-raw focus:outline-none focus-visible:ring-2 focus-visible:ring-rose-400 focus-visible:ring-offset-2',
      'focus-visible:ring-offset-[#0f252c]'
    ].join(' ').freeze

    SIXTEEN_CLASSES = [
      'inline-flex items-center gap-1 rounded-lg border border-amber-400/50 bg-amber-500/15 px-3 py-1',
      'text-xs font-medium text-amber-200 transition-colors',
      'hover:border-amber-400/70 hover:bg-amber-500/25 hover:text-amber-100',
      'focus:outline-none focus-visible:ring-2 focus-visible:ring-amber-400 focus-visible:ring-offset-2',
      'focus-visible:ring-offset-[#0f252c]'
    ].join(' ').freeze

    # Thumb's translucent chip at the featured badge's dimensions, for the popular cover strip.
    RANK_STRIP_CLASSES = [
      'absolute left-2 top-2 z-10 flex h-7 min-w-[1.75rem] items-center justify-center',
      'token-raw rounded-lg border border-slate-400/50 bg-slate-900/55 px-1.5 text-sm font-medium text-white shadow-sm',
      'backdrop-blur-[2px] pointer-events-none'
    ].join(' ').freeze

    RANK_CLASSES = {
      featured: RANK_FEATURED_CLASSES,
      thumb: RANK_THUMB_CLASSES,
      strip: RANK_STRIP_CLASSES
    }.freeze

    VARIANT_CLASSES = {
      stat_views: STAT_VIEWS_CLASSES,
      stat_rating: STAT_RATING_CLASSES,
      chapters: CHAPTERS_CLASSES,
      status: STATUS_CLASSES,
      genre: GENRE_CLASSES,
      adult: ADULT_CLASSES,
      eighteen: ADULT_CLASSES,
      sixteen: SIXTEEN_CLASSES
    }.freeze

    ADULT_ICON_CLASSES = 'h-3.5 w-3.5 shrink-0'

    ICON_CLASSES = {
      stat_views: 'h-3 w-3 shrink-0 text-white/90',
      stat_rating: 'h-2.5 w-2.5 shrink-0 text-amber-200'
    }.freeze
  end
end
