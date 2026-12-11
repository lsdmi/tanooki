# frozen_string_literal: true

module Ui
  # Tailwind / class strings for Ui::AgeRatingNotice. Editorial card: a thin brand rule on top,
  # warm surface, sharp corners. 18+ is the hard gate, so it gets a filled brand icon and button.
  module AgeRatingNoticeStyles
    ROOT = [
      'relative mb-4 border border-line-strong/75 bg-surface/70 px-4 py-3 text-fg backdrop-blur-sm',
      'sm:mb-6 sm:px-5 sm:py-3.5'
    ].join(' ').freeze

    EIGHTEEN_ROOT = "adult-content-disclaimer border-t-2 border-t-brand #{ROOT}".freeze
    SIXTEEN_ROOT = ROOT

    ICON_WRAP = 'flex h-11 w-11 shrink-0 items-center justify-center'
    EIGHTEEN_ICON_WRAP = "#{ICON_WRAP} bg-brand text-fg-on-brand".freeze
    SIXTEEN_ICON_WRAP = "#{ICON_WRAP} bg-brand-subtle text-fg-brand".freeze

    ICON = 'h-5 w-5'

    DESCRIPTION = 'mt-0.5 text-xs leading-relaxed text-fg-secondary sm:text-sm'

    DISMISS_BASE = [
      'w-full shrink-0 px-5 py-2 text-xs font-semibold uppercase tracking-[0.1em] transition-colors',
      'focus:outline-none focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand',
      'sm:w-auto sm:self-center'
    ].join(' ').freeze

    EIGHTEEN_DISMISS = "#{DISMISS_BASE} border border-brand bg-brand text-fg-on-brand hover:opacity-90".freeze
    SIXTEEN_DISMISS = "#{DISMISS_BASE} border border-line-strong/70 bg-main text-fg " \
                      'hover:border-brand/60 hover:text-fg-brand'.freeze
  end
end
