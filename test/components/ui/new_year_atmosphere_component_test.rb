# frozen_string_literal: true

require 'test_helper'

module Ui
  class NewYearAtmosphereComponentTest < ViewComponentTestCase
    test 'renders a hidden snow field with a light flake count' do
      render_inline(NewYearAtmosphereComponent.new)

      assert_selector 'div.new-year-snow[aria-hidden="true"]'
      assert_selector '.new-year-snow span', count: NewYearAtmosphereComponent::FLAKE_COUNT
    end
  end
end
