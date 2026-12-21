# frozen_string_literal: true

require 'test_helper'

module Ui
  class ShowcaseSectionHeaderComponentTest < ViewComponentTestCase
    test 'renders brand bar, volumetric heading, and gradient divider' do
      render_inline(ShowcaseSectionHeaderComponent.new(title: 'Нові', accent: 'релізи', id: 'home-recently-updated'))

      assert_selector 'header h2#home-recently-updated.volumetric-heading', text: 'Нові релізи'
      assert_no_selector 'header h2 span.text-fg-brand'
      assert_selector 'header span.bg-brand[aria-hidden="true"]'
    end

    test 'quiet variant keeps the title and drops the showcase chrome' do
      render_inline(
        ShowcaseSectionHeaderComponent.new(
          title: 'Нові',
          accent: 'релізи',
          id: 'fictions-index-new-releases',
          variant: :quiet
        )
      )

      assert_selector 'header h2#fictions-index-new-releases.volumetric-heading', text: 'Нові релізи'
      assert_includes rendered_content, 'lg:text-xl'
      assert_no_selector 'header span.bg-brand[aria-hidden="true"]'
    end

    test 'quiet variant drops the gold gradient rule' do
      render_inline(
        ShowcaseSectionHeaderComponent.new(
          title: 'Нові',
          accent: 'релізи',
          id: 'fictions-index-new-releases',
          variant: :quiet
        )
      )

      assert_no_selector 'header .from-brand\\/70'
    end

    test 'renders optional trailing action content' do
      render_inline(ShowcaseSectionHeaderComponent.new(title: 'Популярне ранобе')) do
        '<a href="/fictions">Більше</a>'.html_safe
      end

      assert_selector 'header a[href="/fictions"]', text: 'Більше'
    end
  end
end
