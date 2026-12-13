# frozen_string_literal: true

module Ui
  # Editorial surface: sharp hairline border, glass fill, and an optional accent along the top edge.
  class EditorialCardComponent < ViewComponent::Base
    RULES = %i[gradient brand_top none].freeze
    TONES = %i[brand success danger].freeze
    GRADIENTS = {
      brand: 'from-brand/70 via-brand/25',
      success: 'from-status-success-solid/80 via-status-success-solid/25',
      danger: 'from-status-danger-solid/80 via-status-danger-solid/25'
    }.freeze

    def initialize(tag: :section, rule: :gradient, tone: :brand, padding: 'p-6 sm:p-8', **attributes)
      super()
      raise ArgumentError, "unknown rule: #{rule.inspect}" unless RULES.include?(rule)
      raise ArgumentError, "unknown tone: #{tone.inspect}" unless TONES.include?(tone)

      @tag = tag
      @rule = rule
      @tone = tone
      @padding = padding
      @attributes = attributes.dup
      @extra_class = @attributes.delete(:class)
    end

    private

    attr_reader :tag, :rule, :tone, :padding, :extra_class, :attributes

    def card_class
      class_names(
        'relative border border-line/70 bg-surface/65 backdrop-blur-sm',
        padding,
        ('border-t-2 border-t-brand' if rule == :brand_top),
        extra_class
      )
    end

    def gradient_class
      "pointer-events-none absolute inset-x-0 top-0 h-[2px] bg-gradient-to-r #{GRADIENTS.fetch(tone)} to-transparent"
    end
  end
end
