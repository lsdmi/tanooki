# frozen_string_literal: true

require 'test_helper'

module Fictions
  class CatalogRailHelperTest < ActionView::TestCase
    include CatalogRailHelper

    test 'phone rail item shows two covers and a peek, then three from sm' do
      assert_includes fictions_catalog_rail_item_class, 'w-[calc((100%-2rem)/2.6)]'
      assert_includes fictions_catalog_rail_item_class, 'sm:w-[calc((100%-3rem)/3.6)]'
    end

    test 'wider rails show four covers from md, five from lg, and six from xl' do
      assert_includes fictions_catalog_rail_item_class, 'md:w-[calc((100%-4rem)/4.6)]'
      assert_includes fictions_catalog_rail_item_class, 'lg:w-[calc((100%-5rem)/5.6)]'
      assert_includes fictions_catalog_rail_item_class, 'xl:w-[calc((100%-6rem)/6.6)]'
    end

    test 'rail scroller keeps a gap, overflow, and trailing inset' do
      assert_includes fictions_catalog_rail_scroller_class, 'gap-4'
      assert_includes fictions_catalog_rail_scroller_class, 'overflow-x-auto'
      assert_includes fictions_catalog_rail_scroller_class, '[&>:last-child]:me-4'
    end

    test 'rail scroller leaves room for the book hover lift' do
      assert_includes fictions_catalog_rail_scroller_class, 'pt-2'
    end
  end
end
