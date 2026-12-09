# frozen_string_literal: true

require 'test_helper'

module Root
  class HeroButtonsComponentTest < ViewComponentTestCase
    test 'every variant links both actions; icon-only names them through aria-labels instead of text' do
      HeroButtonsComponent::VARIANTS.each do |variant|
        render_inline(HeroButtonsComponent.new(
                        variant:, primary_href: '/fictions', primary_label: 'До оповідей',
                        secondary_href: '/login', secondary_label: 'Увійти'
                      ))

        if variant == :icon_only
          assert_selector 'a[aria-label="До оповідей"][href="/fictions"]'
          assert_selector 'a[aria-label="Увійти"][href="/login"]'
        else
          assert_selector 'a[href="/fictions"]', text: /До оповідей/
          assert_selector 'a[href="/login"]', text: /Увійти/
        end
      end
    end

    test 'icon-only variant names its links for assistive tech' do
      render_inline(HeroButtonsComponent.new(
                      variant: :icon_only, primary_href: '/fictions', primary_label: 'До оповідей',
                      secondary_href: '/login', secondary_label: 'Увійти'
                    ))

      assert_selector 'a[aria-label="До оповідей"][href="/fictions"]'
      assert_selector 'a[aria-label="Увійти"][href="/login"]'
    end

    test 'an unknown variant is rejected' do
      assert_raises(ArgumentError) do
        render_inline(HeroButtonsComponent.new(
                        variant: :neon, primary_href: '/', primary_label: 'A', secondary_href: '/', secondary_label: 'B'
                      ))
      end
    end
  end
end
