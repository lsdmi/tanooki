# frozen_string_literal: true

require 'test_helper'

module Fictions
  class HeroBandComponentTest < ViewComponentTestCase
    setup do
      @fiction = fictions(:one)
      @user = users(:user_one)
    end

    test 'genres sit under the title as quiet links' do
      render_hero

      assert_selector "h1#fiction-title ~ ul[aria-label='Жанри'] a[href='/fictions/genres/genre-alpha']",
                      text: 'Жанр Альфа'
    end

    test 'title, original titles and the status pill' do
      @fiction.update!(english_title: 'English Title', alternative_title: 'Original',
                       completed_at: nil, chapter_count: 2, last_chapter_at: 1.day.ago)
      render_hero

      assert_selector 'h1#fiction-title', text: @fiction.title
      assert_text 'English Title · Original'
      assert_selector 'span', text: 'Видається'
    end

    test 'credits put the team with more chapters first' do
      other = scanlators(:two)
      FictionScanlator.create!(fiction: @fiction, scanlator: other)
      [chapters(:one), chapters(:two)].each { |chapter| ChapterScanlator.create!(chapter:, scanlator: other) }
      extra = Chapter.create!(fiction: @fiction, user: @user, title: 'Extra', number: 3, content: 'x' * 500,
                              scanlator_ids: [other.id])
      ChapterScanlator.create!(chapter: extra, scanlator: other)
      render_hero

      assert_selector 'p.author', text: /Переклад:\s+Two, One/
    end

    test 'credits link the author and every translation team' do
      @fiction.update!(author: 'Автор Твору')
      render_hero

      assert_selector 'a.underline', text: 'Автор Твору'
      @fiction.scanlators.each { |scanlator| assert_selector "a.underline[href='/scanlators/#{scanlator.slug}']" }
    end

    test 'stats name the original language as a fact about the work, not the translation' do
      @fiction.origin = :korean
      render_hero

      assert_selector "li[title='Мова оригіналу']", text: /Мова оригіналу:\s+Корейська/
      assert_selector 'p.author', text: /Переклад:/

      @fiction.origin = :nknown
      render_hero

      assert_no_selector "li[title='Мова оригіналу']"
    end

    test 'age rating stays off the cover and out of the tag row' do
      @fiction.update!(content_rating: :eighteen)
      render_hero

      assert_no_selector '.book-object-cover span', text: '18+'
      assert_no_selector 'span.max-md\:hidden', text: '18+'
    end

    test '16+ stays off the cover' do
      @fiction.update!(content_rating: :sixteen)
      render_hero

      assert_no_selector '.book-object-cover span', text: '16+'
    end

    test 'no age tag for works without an age rating' do
      @fiction.update!(content_rating: :everyone)
      render_hero

      assert_no_selector '.book-object-cover span', text: '18+'
      assert_no_selector '.book-object-cover span', text: '16+'
    end

    test 'hero omits the washed cover backdrop' do
      @fiction.cover.attach(valid_cover_upload)
      @fiction.banner.attach(valid_cover_upload)
      render_hero

      assert_no_selector 'source[media]', visible: :all
      assert_selector '.book-object-cover img', count: 1, visible: :all
    end

    test 'notice slot renders with the cover first on a narrow screen' do
      render_inline(component(user: nil)) { |hero| hero.with_notice { 'Статус перекладу' } }

      assert_text 'Статус перекладу'
      assert_selector '.max-md\\:order-first'
    end

    test 'logged out offers sign-in instead of the shelf picker' do
      render_hero(user: nil)

      assert_selector '[data-controller="guest-continue"]'
      assert_selector 'a', text: 'Додати до читальні'
      assert_no_selector '[data-controller~="bottom-sheet"]'
    end

    test 'logged in gets the shelf picker' do
      render_hero

      assert_selector '[data-controller~="bottom-sheet"]'
      assert_no_selector '[data-controller="guest-continue"]'
    end

    private

    def component(user: @user)
      HeroBandComponent.new(fiction: @fiction, presenter: FictionShowPresenter.new(@fiction, user), user:)
    end

    def render_hero(user: @user)
      render_inline(component(user:))
    end
  end
end
