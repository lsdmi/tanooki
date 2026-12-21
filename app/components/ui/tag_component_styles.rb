# frozen_string_literal: true

module Ui
  # Tailwind class strings for Ui::TagComponent variants and sizes.
  module TagComponentStyles
    OUTLINED_CLASSES = [
      'border border-line-strong bg-main text-fg',
      'hover:bg-surface'
    ].join(' ').freeze

    FILTER_CLASSES = 'border border-brand-hover bg-brand text-fg-on-brand hover:bg-brand-hover'

    # Adult tropes + 18+ rating: translucent rose on the dark page
    ADULT_CLASSES = [
      'token-raw border border-rose-400/50 bg-rose-500/15 text-rose-300',
      'token-raw hover:border-rose-400/70 hover:bg-rose-500/25 hover:text-rose-200',
      'token-raw focus-visible:ring-rose-400'
    ].join(' ').freeze

    # 16+ rating: amber fill distinct from rose 18+
    SIXTEEN_CLASSES = [
      'border border-amber-400/50 bg-amber-500/15 text-amber-200',
      'hover:border-amber-400/70 hover:bg-amber-500/25 hover:text-amber-100',
      'focus-visible:ring-amber-400'
    ].join(' ').freeze

    # snug: the 14 px label in a 24 px pill of the novel page (Figma «Keywords and Genre Tags» 8094:13866).
    SIZE_CLASSES = {
      sm: 'rounded-lg px-2.5 py-0.5 text-xs font-normal',
      snug: 'rounded-lg px-3 py-px text-sm/5 font-normal',
      md: 'rounded-lg px-3 py-1 text-sm font-normal md:rounded-xl'
    }.freeze

    INTERACTIVE_CLASSES = [
      'transition-colors focus:outline-none focus-visible:ring-2',
      'focus-visible:ring-fg-brand focus-visible:ring-offset-2 focus-visible:ring-offset-main'
    ].join(' ').freeze

    COUNT_SIZE_CLASSES = {
      sm: 'min-w-[1.25rem] px-1 py-px text-[10px] leading-4',
      snug: 'min-w-[1.25rem] px-1 py-px text-[10px] leading-4',
      md: 'min-w-[1.5rem] px-1.5 py-0.5 text-xs leading-4'
    }.freeze
  end
end
