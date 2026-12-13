# frozen_string_literal: true

module Ui
  # Small uppercase label above a heading. `:hero` is the page-level kicker, `:section` the one inside cards.
  class KickerComponent < ViewComponent::Base
    SIZES = {
      hero: 'text-xs font-medium uppercase tracking-[0.2em]',
      section: 'text-[11px] font-semibold uppercase tracking-[0.14em]'
    }.freeze
    TONES = {
      brand: 'text-fg-brand',
      success: 'text-status-success-solid',
      danger: 'text-status-danger-solid',
      muted: 'text-fg-muted'
    }.freeze

    def initialize(size: :section, tone: :brand, margin: 'mb-2', html_class: nil)
      super()
      raise ArgumentError, "unknown size: #{size.inspect}" unless SIZES.key?(size)
      raise ArgumentError, "unknown tone: #{tone.inspect}" unless TONES.key?(tone)

      @size = size
      @tone = tone
      @margin = margin
      @html_class = html_class
    end

    private

    attr_reader :size, :tone, :margin, :html_class

    def kicker_class
      class_names(margin, SIZES.fetch(size), TONES.fetch(tone), html_class)
    end
  end
end
