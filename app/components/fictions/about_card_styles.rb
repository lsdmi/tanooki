# frozen_string_literal: true

module Fictions
  # Card shell shared by the About tab sidebar blocks.
  module AboutCardStyles
    OUTLINE = 'border border-line/70 border-t-2 border-t-brand/55'
    SHELL = "relative flex flex-col overflow-visible rounded-none bg-surface/55 backdrop-blur-sm #{OUTLINE}".freeze
    PANEL = 'flex flex-col'
    # Dividers come from the section that owns them, so an empty lazy frame never draws a stray line.
    RATING_CARD = 'relative flex flex-col gap-3 overflow-visible pb-6 border-b border-line-strong/70 md:gap-4'
    SHELVES_CARD = 'relative flex flex-col gap-4 overflow-visible py-6'
    HONORS_CARD = 'relative flex flex-col gap-4 overflow-visible'
    HONORS_SLOT = 'block [&:has(section)]:border-t [&:has(section)]:border-line-strong/70 [&:has(section)]:pt-6'
    TITLE = 'text-[11px]/4 font-semibold uppercase tracking-[0.18em] text-fg-brand'
    SMALL_TITLE = 'text-[11px]/4 font-semibold uppercase tracking-[0.18em] text-fg-brand'
  end
end
