# frozen_string_literal: true

module Ui
  # ⓘ toggle that opens a short explanation in a popover. A <details> element, so tap and keyboard work without JS.
  # `icon_only:` keeps the label for screen readers only.
  class InfoHintComponent < ViewComponent::Base
    include StrokeIconHelper

    ALIGN_CLASSES = { start: 'left-0', center: 'left-1/2 -translate-x-1/2', end: 'right-0' }.freeze
    BASE = 'inline-flex cursor-pointer list-none items-center justify-center gap-1.5 transition-colors ' \
           'focus:outline-none focus-visible:ring-2 focus-visible:ring-brand [&::-webkit-details-marker]:hidden'
    TRIGGER_TEXT = "#{BASE} text-[11px]/4 font-semibold uppercase tracking-[0.14em] text-fg-muted " \
                   'hover:text-fg-brand'.freeze
    TRIGGER_ICON_ONLY = "#{BASE} size-7 border border-line-strong/80 bg-surface/60 text-fg-muted " \
                        'hover:border-brand/60 hover:text-fg-brand'.freeze

    def initialize(label:, text:, icon_only: false, align: :start)
      super()
      @label = label
      @text = text
      @icon_only = icon_only
      @align = align
    end

    private

    attr_reader :label, :text, :icon_only

    def popover_classes
      'absolute top-full z-20 mt-2 w-64 max-w-[calc(100vw-2rem)] rounded-none border border-line border-t-2 ' \
        "border-t-brand bg-main p-3.5 text-xs/5 text-fg-secondary shadow-popover #{ALIGN_CLASSES.fetch(@align)}"
    end
  end
end
