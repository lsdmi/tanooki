# frozen_string_literal: true

require 'test_helper'

module Fictions
  class ShowcaseSlideOverlayComponentTest < ViewComponentTestCase
    setup do
      @fiction = fictions(:one)
      @fiction.banner.attach(showcase_banner_upload)
      @fiction.lettering.attach(showcase_lettering_upload)
    end

    test 'slide shows the banner and the lettering' do
      render_inline(overlay)

      assert_selector 'img[fetchpriority="high"]'
      assert_selector "img[alt='#{@fiction.title}']"
      assert_selector '.fictions-showcase-banner'
    end

    test 'only the lettering links to the fiction' do
      render_inline(overlay)

      assert_selector "a[href='/fictions/#{@fiction.slug}'] img[alt='#{@fiction.title}']"
      assert_selector 'a', count: 1
    end

    test 'slide drops the book, kicker, and old actions' do
      render_inline(overlay)

      assert_no_selector '.book-object'
      assert_no_text 'Вітрина'
      assert_no_text 'Про твір'
    end

    test 'banner and lettering load eagerly' do
      render_inline(overlay)

      assert_selector 'img[loading="eager"]', count: 2
      assert_no_selector 'img[loading="lazy"]'
    end

    test 'ukrainian original shows the origin badge' do
      @fiction.update!(origin: :ukrainian)
      render_inline(overlay)

      badge = "img[src*='baka-origin-badge'][width='648'][height='144'][data-showcase-origin-badge]"

      assert_selector "#{badge}[alt='#{I18n.t('fictions.showcase.origin_badge')}']"
      assert_selector 'img[loading="eager"]', count: 3
    end

    test 'translated work omits the origin badge' do
      render_inline(overlay)

      assert_no_selector "img[alt='#{I18n.t('fictions.showcase.origin_badge')}']"
    end

    private

    def overlay
      ShowcaseSlideOverlayComponent.new(fiction: @fiction, href: "/fictions/#{@fiction.slug}")
    end
  end
end
