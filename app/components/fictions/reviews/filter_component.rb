# frozen_string_literal: true

module Fictions
  module Reviews
    # «Усі / Відгуки (N)» above the comments of a fiction. Shown only when the fiction has reviews, so a fiction
    # without any keeps the plain comments tab. Links stay inside the comments frame and keep the order.
    class FilterComponent < ViewComponent::Base
      CHIP_CLASS = 'inline-flex items-center rounded-none border px-3 py-1.5 text-xs/5 font-semibold uppercase ' \
                   'tracking-[0.1em] transition-colors focus:outline-none focus-visible:ring-2 ' \
                   'focus-visible:ring-line-strong'
      ACTIVE_CLASS = 'border-amber-600 bg-amber-600 text-white'
      IDLE_CLASS = 'border-line-strong/70 bg-surface/55 text-fg-secondary backdrop-blur-sm ' \
                   'hover:border-amber-500/60 hover:text-fg-brand'

      def initialize(fiction:, order:, reviews_only:)
        super()
        @fiction = fiction
        @order = order
        @reviews_only = reviews_only
      end

      def render? = fiction.reviews_count.positive?

      private

      attr_reader :fiction, :order, :reviews_only

      def chip_class(active) = "#{CHIP_CLASS} #{active ? ACTIVE_CLASS : IDLE_CLASS}"

      def all_path = comments_fiction_path(fiction, order:)

      def reviews_path = comments_fiction_path(fiction, order:, filter: 'reviews')
    end
  end
end
