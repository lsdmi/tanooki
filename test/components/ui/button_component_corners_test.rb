# frozen_string_literal: true

require 'test_helper'

module Ui
  class ButtonComponentCornersTest < ViewComponentTestCase
    test 'rounds corners by default and drops them with corners: :square' do
      render_inline(ButtonComponent.new(label: 'Календар', variant: :outline, size: :sm))

      assert_selector 'button.rounded-lg', text: 'Календар'

      render_inline(ButtonComponent.new(label: 'Календар', variant: :outline, size: :sm, corners: :square))

      assert_selector 'button.rounded-none', text: 'Календар'
      assert_no_selector 'button.rounded-lg'
    end

    test 'square corners also apply to icon-only buttons' do
      render_inline(ButtonComponent.new(label: 'Закрити', icon_only: true, size: :md, corners: :square)) { '×' }

      assert_selector 'button.rounded-none.size-9[aria-label="Закрити"]'
    end

    test 'square primary buttons match the orange library button' do
      render_inline(ButtonComponent.new(label: 'Сховище', variant: :primary, size: :md, corners: :square))

      assert_selector 'button.bg-brand.shadow-sm.px-5.py-2\.5.font-bold.uppercase', text: 'Сховище'
      assert_no_selector 'button.text-sm'
    end

    test 'rejects an unknown corners value' do
      assert_raises(ArgumentError) { ButtonComponent.new(label: 'Дія', corners: :pill) }
    end
  end
end
