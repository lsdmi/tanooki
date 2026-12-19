# frozen_string_literal: true

module Library
  # Tailwind class strings for Library::EntryComponent: cover-first book shelf card (2x4 on desktop).
  module EntryComponentStyles
    ROW = 'library-entry group relative flex flex-col'
    ROW_UNREAD = ROW

    COVER_CELL = 'relative w-full'
    COVER_LINK = 'group/cover relative block aspect-[2/3] overflow-hidden ' \
                 'rounded-none bg-surface-strong transition-[filter,transform] duration-300 ease-out ' \
                 'hover:brightness-105 focus:outline-none focus-visible:ring-2 focus-visible:ring-inset ' \
                 'focus-visible:ring-brand'
    COVER = 'absolute inset-0 size-full object-cover'

    UNREAD_DOT = 'absolute left-2 top-2 z-10 size-3 rounded-full bg-brand ring-2 ring-surface ' \
                 'group-data-[read=true]:hidden'

    MENU_CELL = 'shrink-0'

    PROGRESS_TRACK = 'mt-2.5 h-[2px] w-full overflow-hidden bg-line-strong/60'
    PROGRESS_FILL = 'h-full bg-amber-500 dark:bg-amber-400'

    INFO_CELL = 'mt-2 flex min-w-0 flex-col gap-0.5'
    TITLE_LINK = '[text-shadow:0_1px_0_rgb(255_255_255/0.85),0_2px_6px_rgb(15_23_42/0.12)] ' \
                 'dark:[text-shadow:0_1px_0_rgb(0_0_0/0.75),0_2px_8px_rgb(0_0_0/0.45)] ' \
                 'line-clamp-2 text-xs font-semibold leading-snug text-fg transition-colors ' \
                 'duration-200 hover:text-fg-brand focus:outline-none focus-visible:ring-2 focus-visible:ring-brand ' \
                 'sm:text-sm'
    META = 'line-clamp-1 text-xs/5 text-fg-muted'
    UNREAD_META = 'line-clamp-1 text-xs/5 font-medium text-fg-brand group-data-[read=true]:font-normal ' \
                  'group-data-[read=true]:text-fg-muted'

    # The arrow is a CSS pseudo-element. The content value needs real quotes around '→', so this one string is
    # double-quoted; escaped single quotes compile to an invalid content value and the arrow disappears.
    ACTION_CELL = 'mt-auto flex items-center justify-between gap-2 pt-1.5'
    LINK_CTA_BASE = 'inline-flex items-center gap-1 text-xs font-semibold transition-colors ' \
                    'focus:outline-none focus-visible:ring-2 focus-visible:ring-brand ' \
                    "after:inline-block after:transition-transform after:content-['→'] " \
                    'group-hover:after:translate-x-1 sm:text-sm'
    PRIMARY_CTA = "#{LINK_CTA_BASE} text-fg-brand hover:text-fg-brand-hover".freeze
    SECONDARY_CTA = "#{LINK_CTA_BASE} text-fg-muted hover:text-fg-brand".freeze
    OFFICIAL_CTA = 'inline-flex items-center gap-1.5 text-xs font-semibold text-fg-muted transition-colors ' \
                   'hover:text-fg-brand focus:outline-none focus-visible:ring-2 focus-visible:ring-brand sm:text-sm'
  end
end
