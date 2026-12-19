# frozen_string_literal: true

require 'test_helper'

module Fictions
  class ShowcaseSlideOverlayLayoutTest < ViewComponentTestCase
    SampleFiction = Struct.new(:title, :description, :author, :average_rating, :views, keyword_init: true)

    setup do
      @fiction = SampleFiction.new(
        title: 'Точка зору всезнаючого читача',
        description: 'Життя Кіма Докджі обертається навколо читання одного веб-роману.',
        author: 'singNsong',
        average_rating: 4.9,
        views: 25_700
      )
      @links = { read: '/read', fiction: '/fiction' }
    end

    test 'overlay uses the content rail' do
      html = render_overlay

      assert_includes html, 'max-w-[1300px]'
    end

    test 'overlay uses page type and the accent word' do
      html = render_overlay

      assert_includes html, 'text-fg'
      assert_includes html, 'from-amber-500'
      assert_includes html, '[text-shadow:none]'
    end

    test 'overlay title stays a clamped hero heading' do
      render_inline(overlay)

      assert_text 'Точка зору всезнаючого читача'
      assert_includes render_overlay, 'hub-hero-title'
      assert_includes render_overlay, 'line-clamp-3'
    end

    test 'medium titles keep the display size' do
      html = render_overlay

      assert_includes html, 'lg:text-[2.75rem]'
      assert_includes html, 'читача'
    end

    test 'read button uses the brand fill' do
      html = render_overlay

      assert_includes html, 'bg-brand'
      assert_includes html, 'text-fg-on-brand'
    end

    test 'overlay skips the old media heading and loud kicker' do
      html = render_overlay

      assert_not_includes html, 'display-heading-media'
      assert_not_includes html, 'ВІТРИНА'
    end

    test 'blurb stays visible and clamped' do
      blurb = blurb_node

      assert_includes blurb['class'], 'line-clamp-2'
      assert_includes blurb['class'], 'text-fg'
      assert_includes blurb['class'], 'mt-3.5'
    end

    test 'blurb has no quote rule and stays on small screens' do
      blurb = blurb_node

      assert_not_includes blurb['class'], 'border-l-2'
      assert_not_includes blurb['class'], 'max-sm:hidden'
    end

    test 'meta row stays quieter than the blurb' do
      details = details_node

      assert_includes details['class'], 'text-fg-muted'
      assert_includes details['class'], 'text-[11px]'
    end

    test 'cover card renders the standing book' do
      render_cover_overlay

      assert_selector 'img'
      assert_selector '.book-object .book-object-spine'
      assert_selector 'a.book-object-cover'
    end

    test 'cover card keeps the page block and drops the old plate' do
      render_cover_overlay

      assert_selector '.book-object .book-object-pages'
      assert_no_selector 'a.tactile-book'
      assert_no_selector '.fictions-showcase-plate'
    end

    private

    def overlay
      ShowcaseSlideOverlayComponent.new(fiction: @fiction, links: @links, layout: :responsive)
    end

    def render_overlay
      render_inline(overlay).to_html
    end

    def blurb_node
      rendered = render_inline(overlay)
      rendered.css('p').find { |node| node.text.include?('Життя Кіма') }
    end

    def details_node
      rendered = render_inline(overlay)
      rendered.css('p').find { |node| node.text.include?('4,9') }
    end

    def render_cover_overlay
      fiction = fictions(:one)
      fiction.cover.attach(valid_cover_upload) unless fiction.cover.attached?
      render_inline(
        ShowcaseSlideOverlayComponent.new(fiction: fiction, links: @links, layout: :responsive)
      )
    end
  end
end
