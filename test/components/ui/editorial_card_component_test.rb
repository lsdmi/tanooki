# frozen_string_literal: true

require 'test_helper'

module Ui
  class EditorialCardComponentTest < ViewComponentTestCase
    test 'renders sharp glass surface with a gradient rule by default' do
      render_inline(EditorialCardComponent.new) { 'Текст' }

      assert_selector 'section.border-line\/70.bg-surface\/65', text: 'Текст'
      assert_selector 'section > div.h-\[2px\][aria-hidden="true"]'
    end

    test 'uses brand top border instead of the gradient rule when requested' do
      render_inline(EditorialCardComponent.new(rule: :brand_top, tag: :div)) { 'Текст' }

      assert_selector 'div.border-t-2.border-t-brand', text: 'Текст'
      assert_no_selector 'div > div.h-\[2px\]'
    end

    test 'applies anchor id for in-page navigation' do
      render_inline(EditorialCardComponent.new(id: 'operator', class: 'scroll-mt-24')) { 'Текст' }

      assert_selector 'section#operator.scroll-mt-24', text: 'Текст'
    end

    test 'rejects unknown rule' do
      assert_raises(ArgumentError) { EditorialCardComponent.new(rule: :shadow) }
    end
  end
end
