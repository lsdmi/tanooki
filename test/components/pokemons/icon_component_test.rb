# frozen_string_literal: true

require 'test_helper'

module Pokemons
  class IconComponentTest < ViewComponentTestCase
    test 'renders a decorative trophy stroke' do
      render_inline(IconComponent.new(:trophy))

      assert_selector 'svg[aria-hidden=true].size-3\\.5'
      assert_selector 'svg path', count: IconComponent::PATHS.fetch(:trophy).size
    end

    test 'binoculars keep a fixed Lucide size' do
      render_inline(IconComponent.new(:binoculars, size: 'size-3'))

      assert_selector 'svg[width="12"][height="12"]'
      assert_selector 'svg path[d*="c0-1.39 2-2.962 2-4.829"]'
    end
  end
end
