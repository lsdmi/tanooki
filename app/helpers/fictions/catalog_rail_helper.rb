# frozen_string_literal: true

module Fictions
  # Shared catalog rail: two covers and a peek below sm, then 3 / 4 / 5, and six from xl.
  module CatalogRailHelper
    SCROLLER_CLASS = [
      '-mr-4 -mt-2 flex snap-x snap-mandatory gap-4 overflow-x-auto overscroll-x-contain pt-2 pb-1',
      '[&>:last-child]:me-4',
      '[-webkit-overflow-scrolling:touch]'
    ].join(' ').freeze

    ITEM_CLASS = [
      'w-[calc((100%-2rem)/2.6)] shrink-0 snap-start',
      'sm:w-[calc((100%-3rem)/3.6)]',
      'md:w-[calc((100%-4rem)/4.6)]',
      'lg:w-[calc((100%-5rem)/5.6)]',
      'xl:w-[calc((100%-6rem)/6.6)]'
    ].join(' ').freeze

    def fictions_catalog_rail_scroller_class(*extra)
      [SCROLLER_CLASS, *extra].compact_blank.join(' ')
    end

    def fictions_catalog_rail_item_class(*extra)
      [ITEM_CLASS, *extra].compact_blank.join(' ')
    end
  end
end
