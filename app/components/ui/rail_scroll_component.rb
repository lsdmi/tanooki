# frozen_string_literal: true

module Ui
  # Horizontal rail with minimal prev/next chevrons. The yielded scroller owns overflow.
  class RailScrollComponent < ViewComponent::Base
    renders_one :rail

    def initialize(label:)
      super()
      @label = label
    end

    private

    attr_reader :label

    def arrow_class(side)
      [
        'token-raw absolute top-1/2 z-10 size-9 -translate-y-1/2 items-center justify-center bg-zinc-950/70 ' \
        'token-raw text-white transition-colors hover:bg-zinc-950/90 hover:text-amber-300',
        'focus:outline-none focus-visible:ring-2 focus-visible:ring-brand',
        'max-md:hidden md:inline-flex',
        'dark:bg-page/80 dark:text-fg-muted dark:hover:bg-page/80 dark:hover:text-fg-brand',
        side == :left ? 'left-0' : 'right-0'
      ].join(' ')
    end
  end
end
