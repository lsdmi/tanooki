# frozen_string_literal: true

require 'test_helper'

module Ui
  class NoticeComponentTest < ViewComponentTestCase
    test 'light style uses the subtle status colors' do
      render_inline(NoticeComponent.new(kind: :adult, title: 'Контент 18+', body: 'Лише для дорослих.'))

      assert_selector 'div[role="note"].bg-status-danger-subtle-bg svg.size-4.text-status-danger-solid'
      assert_selector 'p.text-status-danger-solid.font-medium', text: 'Контент 18+'
      assert_selector 'div.text-fg-secondary', text: 'Лише для дорослих.'
    end

    test 'scrim style is a light glass card in light theme and on-media glass in dark' do
      render_inline(NoticeComponent.new(kind: :licensed, style: :scrim, title: 'Офіційна ліцензія', body: 'Текст'))

      assert_selector 'div.bg-surface\\/65.dark\\:bg-overlay-scrim-45.backdrop-blur-md' \
                      '.ring-inset.ring-status-warning-subtle-border.dark\\:ring-status-warning-on-media-border ' \
                      'svg.size-4'
      assert_selector 'p.text-status-warning-solid.dark\\:text-status-warning-on-media-title',
                      text: 'Офіційна ліцензія'
      assert_selector 'div.text-fg-secondary.dark\\:text-status-warning-on-media-fg', text: 'Текст'
    end

    test 'tinted style uses the family subtle background in light and on-media in dark' do
      render_inline(NoticeComponent.new(kind: :teen, style: :tinted, title: 'Контент 16+'))

      assert_selector 'div.bg-status-warning-subtle-bg\\/80.dark\\:bg-status-warning-on-media-bg'
      assert_no_selector 'div.bg-overlay-scrim-45'
    end

    test 'each kind maps to its status family' do
      { adult: 'danger', teen: 'warning', licensed: 'warning', dropped: 'warning', paused: 'warning',
        announced: 'info', finished: 'success' }.each do |kind, family|
        render_inline(NoticeComponent.new(kind:, title: 'Заголовок'))

        assert_selector "div.bg-status-#{family}-subtle-bg"
      end
    end

    test 'renders body from content and an optional action' do
      render_inline(NoticeComponent.new(kind: :licensed, title: 'Ліцензія')) do |notice|
        notice.with_action { '<a href="/official">Офіційне видання</a>'.html_safe }
        '<strong>Видавництво</strong>'.html_safe
      end

      assert_selector 'div strong', text: 'Видавництво'
      assert_selector 'a[href="/official"]', text: 'Офіційне видання'
    end

    test 'keeps the body argument when the block only sets the action' do
      render_inline(NoticeComponent.new(kind: :licensed, title: 'Ліцензія', body: 'Видавництво «А»')) do |notice|
        notice.with_action { '<a href="/official">Офіційне видання</a>'.html_safe }
        "\n  "
      end

      assert_selector 'div', text: 'Видавництво «А»'
    end

    test 'hero notice centers its text and action on a narrow screen' do
      render_inline(NoticeComponent.new(kind: :dropped, style: :scrim, title: 'Без оновлень',
                                        body: 'Текст')) do |notice|
        notice.with_action { '<a href="/continue">Продовжити</a>'.html_safe }
      end

      assert_selector 'div[role="note"].max-md\\:flex-col.max-md\\:text-center'
      assert_selector 'div.max-md\\:justify-center a[href="/continue"]'
    end

    test 'can drop the action on mobile' do
      render_inline(NoticeComponent.new(kind: :licensed, title: 'Ліцензія', action_on_mobile: false)) do |notice|
        notice.with_action { '<a href="/official">Офіційне видання</a>'.html_safe }
      end

      assert_selector 'div.max-md\\:hidden a[href="/official"]'
    end

    test 'omits the body when none is given' do
      render_inline(NoticeComponent.new(kind: :finished, title: 'Переклад завершено'))

      assert_selector 'p', text: 'Переклад завершено'
      assert_no_selector 'div.text-fg-secondary'
    end

    test 'rejects unknown kind and style' do
      assert_raises(ArgumentError) { NoticeComponent.new(kind: :unknown, title: 'X') }
      assert_raises(ArgumentError) { NoticeComponent.new(kind: :adult, title: 'X', style: :banner) }
    end
  end
end
