# frozen_string_literal: true

module Library
  # Tailwind class strings for Library::EntryComponent.
  # Phone: a dense reading row. md and up: cover-first book shelf card.
  module EntryComponentStyles
    ROW = 'library-entry group relative flex items-start gap-3 border-b border-line/60 py-3 ' \
          'md:flex-col md:gap-0 md:border-b-0 md:py-0'
    ROW_UNREAD = ROW

    COVER_CELL = 'relative w-14 shrink-0 md:w-full'
    COVER_LINK = 'group/cover relative block aspect-[3/4] overflow-hidden ' \
                 'rounded-none bg-surface-strong transition-[filter,transform] duration-300 ease-out ' \
                 'hover:brightness-105 focus:outline-none focus-visible:ring-2 focus-visible:ring-inset ' \
                 'focus-visible:ring-brand'
    COVER = 'absolute inset-0 size-full object-cover'

    UNREAD_DOT = 'absolute left-1 top-1 z-10 size-2.5 rounded-full bg-brand ring-2 ring-surface ' \
                 'md:left-2 md:top-2 md:size-3 group-data-[read=true]:hidden'

    BODY_CELL = 'flex min-w-0 flex-1 flex-col gap-1 md:contents'
    MENU_CELL = 'shrink-0'

    PROGRESS_TRACK = 'h-[2px] w-full overflow-hidden bg-line-strong/60 md:mt-2.5'
    PROGRESS_FILL = 'h-full bg-amber-400'

    INFO_CELL = 'flex min-w-0 flex-col gap-0.5 md:mt-2'
    TITLE_LINK = 'line-clamp-2 text-sm font-medium leading-snug text-fg transition-colors duration-200 ' \
                 'hover:text-fg-brand focus:outline-none focus-visible:ring-2 focus-visible:ring-brand ' \
                 'md:font-normal lg:font-semibold'
    META = 'line-clamp-2 text-xs/5 text-fg-muted md:line-clamp-1'
    UNREAD_META = 'line-clamp-2 text-xs/5 font-medium text-fg-brand group-data-[read=true]:font-normal ' \
                  'group-data-[read=true]:text-fg-muted md:line-clamp-1'

    # The arrow is a CSS pseudo-element. The content value needs real quotes around '→', so this one string is
    # double-quoted; escaped single quotes compile to an invalid content value and the arrow disappears.
    ACTION_CELL = 'flex items-center justify-between gap-2 md:mt-auto md:pt-1.5'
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
