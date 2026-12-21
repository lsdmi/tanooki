# frozen_string_literal: true

require 'test_helper'

module Ui
  class PageHeroComponentTest < ViewComponentTestCase
    test 'renders watermark, kicker, and heading with gradient accent' do
      render_inline(PageHeroComponent.new(kicker: 'Про проєкт', title: 'Про', accent: 'Бака', watermark: 'БАКА'))

      assert_selector 'header span[aria-hidden="true"]', text: 'БАКА'
      assert_selector 'header p', text: 'Про проєкт'
      assert_selector 'header h1.hub-hero-title', text: 'Про Бака'
    end

    test 'renders catalog variant with wide column and large watermark' do
      render_inline(PageHeroComponent.new(kicker: 'Каталог', title: 'Сховище', accent: 'Баки', watermark: 'СХОВИЩЕ',
                                          variant: :catalog))

      assert_selector 'header.mb-8 span[aria-hidden="true"]', text: 'СХОВИЩЕ'
      assert_selector 'header div.max-w-2xl h1', text: 'Сховище Баки'
    end

    test 'rejects unknown variant' do
      assert_raises(ArgumentError) { PageHeroComponent.new(kicker: 'x', title: 'y', variant: :huge) }
    end

    test 'renders the quiet variant without a watermark' do
      render_inline(PageHeroComponent.new(kicker: 'Каталог', title: 'Сховище', accent: 'Баки', watermark: 'СХОВИЩЕ',
                                          variant: :quiet))

      assert_no_selector 'header span[aria-hidden="true"]', text: 'СХОВИЩЕ'
      assert_selector 'header.mb-4 h1', text: 'Сховище Баки'
    end

    test 'omits watermark and accent when not given' do
      render_inline(PageHeroComponent.new(kicker: 'Правила', title: 'Правила')) { '<p>Опис</p>'.html_safe }

      assert_no_selector 'header span[aria-hidden="true"]'
      assert_no_selector 'h1 span'
      assert_selector 'header p', text: 'Опис'
    end
  end
end
