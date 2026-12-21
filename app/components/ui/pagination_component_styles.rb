# frozen_string_literal: true

module Ui
  # Tailwind class strings for Ui::PaginationComponent (translate page style).
  module PaginationComponentStyles
    PAGE_CLASSES = [
      'px-3 py-2 text-sm font-medium',
      'text-fg',
      'bg-surface-strong',
      'border border-line-strong',
      'hover:bg-surface-hover',
      'transition-colors duration-200'
    ].join(' ').freeze

    CURRENT_CLASSES = [
      'px-3 py-2 text-sm font-medium',
      'text-fg-on-brand bg-brand',
      'border border-brand-hover',
      'cursor-default pointer-events-none'
    ].join(' ').freeze

    # Quiet chips like the scanlator header stats — no brand fill.
    # Fixed size-10 squares (min-w-10 is not in the built CSS) so "1" matches "2"/"3".
    PILL_PAGE_CLASSES = [
      'inline-flex size-10 items-center justify-center rounded-lg p-0',
      'text-sm font-medium text-fg',
      'border-2 border-line-strong bg-surface/40 backdrop-blur-sm',
      'hover:bg-surface/70',
      'transition-colors duration-200'
    ].join(' ').freeze

    PILL_CURRENT_CLASSES = [
      'inline-flex size-10 items-center justify-center rounded-lg p-0',
      'text-sm font-medium text-fg',
      'border-2 border-fg bg-surface shadow-sm backdrop-blur-sm',
      'cursor-default pointer-events-none'
    ].join(' ').freeze

    GAP_CLASSES = 'px-3 py-2 text-sm font-medium text-fg-muted cursor-default'
    PILL_GAP_CLASSES = [
      'inline-flex size-10 items-center justify-center rounded-lg p-0',
      'text-sm font-medium text-fg-muted cursor-default'
    ].join(' ').freeze

    VARIANTS = %i[default pill].freeze
  end
end
