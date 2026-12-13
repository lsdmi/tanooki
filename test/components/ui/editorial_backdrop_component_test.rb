# frozen_string_literal: true

require 'test_helper'

module Ui
  class EditorialBackdropComponentTest < ViewComponentTestCase
    test 'renders the backdrop without sparks by default' do
      render_inline(EditorialBackdropComponent.new)

      assert_selector 'div.home-backdrop.absolute.inset-0[aria-hidden="true"]'
      assert_no_selector '.home-sparks'
    end

    test 'renders the requested number of sparks' do
      render_inline(EditorialBackdropComponent.new(sparks: 12))

      assert_selector '.home-sparks span', count: 12
    end

    test 'fixed position stays behind the viewport on the z-0 layer' do
      render_inline(EditorialBackdropComponent.new(position: :fixed, sparks: 28))

      assert_selector 'div.home-backdrop.fixed.inset-0.z-0'
      assert_selector 'div.home-sparks.fixed.z-0.overflow-hidden span', count: 28
    end

    test 'rejects unknown position and negative sparks' do
      assert_raises(ArgumentError) { EditorialBackdropComponent.new(position: :sticky) }
      assert_raises(ArgumentError) { EditorialBackdropComponent.new(sparks: -1) }
    end
  end
end
