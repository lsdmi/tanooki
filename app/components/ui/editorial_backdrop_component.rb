# frozen_string_literal: true

module Ui
  # Warm amber atmosphere behind editorial pages: the `home-backdrop` tint and optional `home-sparks` particles.
  # `:fixed` stays behind the viewport while scrolling (home, catalogs); `:absolute` scrolls with the page.
  class EditorialBackdropComponent < ViewComponent::Base
    POSITIONS = %i[absolute fixed].freeze

    def initialize(position: :absolute, sparks: 0)
      super()
      raise ArgumentError, "unknown position: #{position.inspect}" unless POSITIONS.include?(position)
      raise ArgumentError, 'sparks must be a non-negative integer' unless sparks.is_a?(Integer) && sparks >= 0

      @position = position
      @sparks = sparks
    end

    private

    attr_reader :position, :sparks

    def layer_class
      class_names('pointer-events-none', position.to_s, 'inset-0', ('z-0' if position == :fixed))
    end

    def sparks_class
      class_names('home-sparks', layer_class, 'overflow-hidden')
    end
  end
end
