# frozen_string_literal: true

require 'test_helper'

module Ui
  class RailScrollComponentTest < ViewComponentTestCase
    test 'renders prev and next chevrons around the rail' do
      render_inline(RailScrollComponent.new(label: 'Популярне ранобе')) do |rail|
        rail.with_rail { '<div data-rail-scroll-target="scroller">Рейка</div>'.html_safe }
      end

      assert_selector '[data-controller="rail-scroll"]'
      assert_selector 'button[aria-label$="Популярне ранобе"][hidden]', count: 2, visible: false
      assert_text 'Рейка'
    end
  end
end
