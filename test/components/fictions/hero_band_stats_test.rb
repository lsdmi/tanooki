# frozen_string_literal: true

require 'test_helper'

module Fictions
  class HeroBandStatsTest < ViewComponentTestCase
    CHAPTER_TOTAL_HINT = 'Загальна кількість розділів встановлюється командою. ' \
                         'Вона може відрізнятися і не завжди оновлюється.'

    setup do
      @fiction = fictions(:one)
      @user = users(:user_one)
    end

    test 'stats line compacts large view counts' do
      @fiction.update!(views: 5100, chapter_count: 106)
      render_hero

      assert_selector 'li', text: '5.1т переглядів'
    end

    test 'open translation shows chapters out of the known total' do
      @fiction.update!(views: 5100, chapter_count: 106)
      render_hero

      assert_selector 'li', text: '2 / 5'
      assert_selector 'button[aria-label="Про загальну кількість розділів"][aria-expanded="false"]', text: '?'
      assert_selector '#fiction-chapter-total-hint[hidden]', text: CHAPTER_TOTAL_HINT, visible: :all
    end

    test 'stats line without ratings and small view counts' do
      @fiction.fiction_ratings.delete_all
      chapters(:two).update!(status: :draft, scanlator_ids: chapters(:two).scanlators.ids)
      @fiction.update!(views: 22, chapter_count: 99)
      render_hero

      assert_selector 'li', text: /\A\s*—\s*\z/
      assert_selector 'li', text: '22 перегляди'
      assert_selector 'li', text: '1 / 5'
    end

    test 'stats show only the live chapter count when the expected total is unknown' do
      @fiction.update!(expected_chapters: nil)
      render_hero

      assert_selector 'li', text: '2 розділи'
      assert_no_selector 'button[aria-label="Про загальну кількість розділів"]'
    end

    private

    def render_hero
      render_inline(HeroBandComponent.new(fiction: @fiction, presenter: FictionShowPresenter.new(@fiction, @user),
                                          user: @user))
    end
  end
end
