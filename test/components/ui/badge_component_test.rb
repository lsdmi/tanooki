# frozen_string_literal: true

require 'test_helper'

module Ui
  class BadgeComponentTest < ViewComponentTestCase
    test 'renders brand badge uppercase by default' do
      render_inline(BadgeComponent.new) { '12 творів' }

      assert_selector 'span.uppercase.text-fg-brand', text: '12 творів'
    end

    test 'renders rating variant with the raw-palette marker' do
      render_inline(BadgeComponent.new(variant: :eighteen, size: :xs)) { '18+' }

      assert_selector 'span.token-raw.text-rose-400.text-\[10px\]', text: '18+'
    end

    test 'can drop uppercase for sentence labels' do
      render_inline(BadgeComponent.new(uppercase: false)) { '2 звіти' }

      assert_no_selector 'span.uppercase'
      assert_selector 'span', text: '2 звіти'
    end

    test 'passes extra class and aria attributes through' do
      render_inline(BadgeComponent.new(class: 'shrink-0', aria: { hidden: true })) { '18+' }

      assert_selector 'span.shrink-0[aria-hidden="true"]', text: '18+'
    end

    test 'rejects unknown variant and size' do
      assert_raises(ArgumentError) { BadgeComponent.new(variant: :neon) }
      assert_raises(ArgumentError) { BadgeComponent.new(size: :huge) }
    end
  end
end
