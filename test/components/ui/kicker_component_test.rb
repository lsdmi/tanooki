# frozen_string_literal: true

require 'test_helper'

module Ui
  class KickerComponentTest < ViewComponentTestCase
    test 'renders hero kicker with wide tracking' do
      render_inline(KickerComponent.new(size: :hero)) { 'Про проєкт' }

      assert_selector 'p.uppercase.tracking-\[0\.2em\].text-fg-brand', text: 'Про проєкт'
    end

    test 'renders section kicker by default' do
      render_inline(KickerComponent.new) { '01 · Спеціалізація' }

      assert_selector 'p.text-\[11px\].tracking-\[0\.14em\]', text: '01 · Спеціалізація'
    end

    test 'renders muted tone for neutral labels' do
      render_inline(KickerComponent.new(tone: :muted, margin: '')) { 'Вхід' }

      assert_selector 'p.text-fg-muted.text-\\[11px\\]', text: 'Вхід'
    end

    test 'rejects unknown size' do
      assert_raises(ArgumentError) { KickerComponent.new(size: :huge) }
    end
  end
end
