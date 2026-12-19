# frozen_string_literal: true

require 'test_helper'

module Fictions
  class ShowcaseSlideOverlayComponentTest < ViewComponentTestCase
    SampleFiction = Struct.new(:title, :description, :author, :average_rating, :views, keyword_init: true)

    def setup
      @fiction = SampleFiction.new(
        title: 'Точка зору всезнаючого читача',
        description: 'Життя Кіма Докджі обертається навколо читання одного веб-роману.',
        author: 'singNsong',
        average_rating: 4.9,
        views: 25_700
      )
      @links = { read: '/read', fiction: '/fiction' }
    end

    test 'mobile minimal shows the title' do
      render_inline(component(layout: :mobile_minimal))

      assert_text 'Точка зору всезнаючого читача'
    end

    test 'mobile minimal hides the read link' do
      render_inline(component(layout: :mobile_minimal))

      assert_no_text 'Читати'
    end

    test 'mobile minimal hides the blurb' do
      render_inline(component(layout: :mobile_minimal))

      assert_no_text 'Життя Кіма'
    end

    test 'responsive layout shows the title' do
      render_inline(component(layout: :responsive))

      assert_text 'Точка зору всезнаючого читача'
    end

    test 'responsive layout shows the kicker and blurb' do
      render_inline(component(layout: :responsive))

      assert_text I18n.t('fictions.showcase.kicker')
      assert_text 'Життя Кіма'
    end

    test 'responsive layout omits editorial tags' do
      render_inline(component(layout: :responsive))

      assert_no_text 'Популярне'
    end

    test 'responsive layout shows rating and author' do
      render_inline(component(layout: :responsive))

      assert_text '4,9'
      assert_text 'singNsong'
    end

    test 'responsive layout shows the read and about links' do
      render_inline(component(layout: :responsive))

      assert_text 'Читати'
      assert_text I18n.t('fictions.showcase.about')
      assert_no_text 'переглядів'
    end

    test 'responsive layout can label the read link as continue' do
      render_inline(
        component(
          layout: :responsive,
          read_label: 'Продовжити',
          continue_note: 'Зупинились на Розділ 2'
        )
      )

      assert_text 'Продовжити'
      assert_text 'Зупинились на Розділ 2'
      assert_no_text 'Читати'
    end

    test 'continue note stays on its own line' do
      rendered = render_inline(
        component(
          layout: :responsive,
          read_label: 'Продовжити',
          continue_note: 'Зупинились на Розділ 2'
        )
      )
      note = rendered.css('p').find { |node| node.text.include?('Зупинились') }

      assert_equal 'Зупинились на Розділ 2', note.text
    end

    test 'another work stays a quiet text action' do
      html = render_inline(
        ShowcaseSlideOverlayComponent.new(
          fiction: @fiction,
          links: @links,
          layout: :responsive,
          another_path: '/fictions/showcase/next'
        )
      ).to_html

      assert_includes html, I18n.t('fictions.showcase.another')
      assert_not_includes html, 'uppercase tracking-[0.12em] text-fg-secondary'
      assert_includes html, 'hover:underline'
    end

    test 'without content rail the overlay skips the page column max width' do
      rendered = render_inline(component(layout: :responsive, content_rail: false))

      assert_no_match(/max-w-\[1300px\]/, rendered.to_html)
      assert_text 'Читати'
    end

    private

    def component(layout:, content_rail: true, read_label: nil, continue_note: nil)
      ShowcaseSlideOverlayComponent.new(
        fiction: @fiction,
        links: @links,
        layout: layout,
        content_rail: content_rail,
        **{ read_label: read_label, continue_note: continue_note }.compact
      )
    end
  end
end
