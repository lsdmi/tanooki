# frozen_string_literal: true

require 'test_helper'

module Fictions
  class ShowcaseSlideOverlayDetailsTest < ViewComponentTestCase
    setup do
      @links = { read: '/read', fiction: '/fiction' }
    end

    test 'long titles keep the whole heading cream' do
      fiction = Struct.new(:title, :description, :author, :average_rating, :views, keyword_init: true).new(
        title: 'Відродження Наноманта: Я стала Сніжною Дівчинкою?',
        description: 'Короткий опис.',
        author: 'Reiii',
        average_rating: 5.0,
        views: 100
      )
      html = render_inline(
        ShowcaseSlideOverlayComponent.new(fiction: fiction, links: @links, layout: :responsive)
      ).to_html

      assert_includes html, 'Дівчинкою?'
      assert_not_includes html, 'from-amber-500'
    end

    test 'responsive layout shows up to three genres' do
      fiction = fictions(:one)
      render_inline(
        ShowcaseSlideOverlayComponent.new(fiction: fiction, links: @links, layout: :responsive)
      )

      fiction.genres.first(3).each { |genre| assert_text genre.name }
    end

    test 'responsive layout shows listing metadata beside the rating' do
      fiction = fictions(:one)
      fiction.update!(chapter_count: 4, last_chapter_at: 2.days.ago, completed_at: nil, paused_at: nil)
      render_inline(
        ShowcaseSlideOverlayComponent.new(fiction: fiction, links: @links, layout: :responsive)
      )

      assert_text I18n.t('fictions.hero.stats.chapters', count: 4)
      assert_text fiction.listing_state_label
      assert_no_text 'тому'
    end

    test 'cover card shows the age ribbon' do
      render_cover_card

      assert_selector 'span', text: '16+'
    end

    test 'cover card keeps the standing book face' do
      render_cover_card

      assert_selector 'a.book-object-cover.lg\\:w-64'
      assert_selector '.book-object.book-object-fit.w-auto'
      assert_selector '.book-object-cast'
    end

    test 'cover card does not stretch the fitted book' do
      render_cover_card

      assert_no_selector '.book-object.book-object-fit.w-full'
    end

    test 'showcase keeps the book on the right' do
      html = render_cover_card

      assert_includes html, 'sm:flex-row-reverse'
      assert_includes html, 'sm:justify-between'
      assert_includes html, 'sm:flex-1'
    end

    test 'showcase does not pin the book to the end of a packed row' do
      html = render_cover_card

      assert_includes html, 'sm:items-center'
      assert_not_includes html, 'sm:justify-end'
    end

    test 'short titles keep the large display size' do
      html = short_title_html

      assert_includes html, 'lg:text-5xl'
      assert_includes html, 'leading-tight'
      assert_not_includes html, 'leading-none'
    end

    test 'short titles keep the book on the right' do
      html = short_title_html

      assert_includes html, 'sm:flex-row-reverse'
      assert_includes html, 'sm:justify-between'
      assert_includes html, 'sm:flex-1'
    end

    test 'short titles do not pack the book toward the copy' do
      html = short_title_html

      assert_includes html, 'sm:items-center'
      assert_not_includes html, 'sm:justify-end'
    end

    private

    def short_title_html
      fiction = Struct.new(:title, :description, :author, :average_rating, :views, keyword_init: true).new(
        title: 'Монолог травниці',
        description: 'Короткий опис.',
        author: 'Хумога Нацу',
        average_rating: 5.0,
        views: 100
      )
      render_inline(
        ShowcaseSlideOverlayComponent.new(fiction: fiction, links: @links, layout: :responsive)
      ).to_html
    end

    def render_cover_card
      fiction = fictions(:two)
      fiction.cover.attach(valid_cover_upload) unless fiction.cover.attached?
      render_inline(
        ShowcaseSlideOverlayComponent.new(fiction: fiction, links: @links, layout: :responsive)
      ).to_html
    end
  end
end
