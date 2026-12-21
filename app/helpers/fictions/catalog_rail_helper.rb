# frozen_string_literal: true

module Fictions
  # Shared catalog rail: two full covers and a peek below sm, three and a peek from sm.
  module CatalogRailHelper
    SCROLLER_CLASS = [
      '-mr-4 flex snap-x snap-mandatory gap-4 overflow-x-auto overscroll-x-contain pb-1',
      '[&>:last-child]:me-4',
      '[-webkit-overflow-scrolling:touch]'
    ].join(' ').freeze

    ITEM_CLASS = [
      'w-[calc((100%-2rem)/2.6)] shrink-0 snap-start',
      'sm:w-[calc((100%-3rem)/3.6)]'
    ].join(' ').freeze

    def fictions_catalog_rail_scroller_class(*extra)
      [SCROLLER_CLASS, *extra].compact_blank.join(' ')
    end

    def fictions_catalog_rail_item_class(*extra)
      [ITEM_CLASS, *extra].compact_blank.join(' ')
    end
  end
end
