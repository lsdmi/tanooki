# frozen_string_literal: true

module Ui
  # Small outlined label: fiction and report counts, 16+/18+ ratings and the 18+ notice.
  # `:brand` is the editorial accent. `:sixteen` and `:eighteen` are rating colours from the raw palette,
  # marked `token-raw`.
  class BadgeComponent < ViewComponent::Base
    VARIANTS = {
      brand: 'border-brand/45 bg-brand-subtle text-fg-brand',
      sixteen: 'token-raw border-amber-500/50 bg-amber-500/15 text-amber-700 dark:text-amber-300',
      eighteen: 'token-raw border-rose-500/50 bg-rose-500/15 text-rose-600 dark:text-rose-400'
    }.freeze
    SIZES = {
      xs: 'px-1.5 py-0.5 text-[10px] tracking-[0.06em]',
      sm: 'px-2 py-0.5 text-[11px] tracking-[0.08em]'
    }.freeze

    def initialize(variant: :brand, size: :sm, uppercase: true, **attributes)
      super()
      raise ArgumentError, "unknown variant: #{variant.inspect}" unless VARIANTS.key?(variant)
      raise ArgumentError, "unknown size: #{size.inspect}" unless SIZES.key?(size)

      @variant = variant
      @size = size
      @uppercase = uppercase
      @attributes = attributes.dup
      @extra_class = @attributes.delete(:class)
    end

    private

    attr_reader :variant, :size, :uppercase, :extra_class, :attributes

    def badge_class
      class_names(
        'inline-flex items-center gap-1 border font-semibold tabular-nums',
        VARIANTS.fetch(variant),
        SIZES.fetch(size),
        ('uppercase' if uppercase),
        extra_class
      )
    end
  end
end
