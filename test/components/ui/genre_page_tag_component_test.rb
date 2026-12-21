# frozen_string_literal: true

require 'test_helper'

module Ui
  class GenrePageTagComponentTest < ViewComponentTestCase
    test 'renders featured rank badge' do
      render_inline(GenrePageTagComponent.new(variant: :rank, label: '1', rank_size: :featured))

      assert_selector 'span.border-slate-300\\/45.bg-slate-900\\/55.text-sm.font-medium.text-white', text: '1'
      assert_selector 'span[aria-label="Місце в рейтингу: 1"]'
    end

    test 'renders thumb rank badge' do
      render_inline(GenrePageTagComponent.new(variant: :rank, label: '3', rank_size: :thumb))

      assert_selector 'span.border-slate-400\\/50.bg-slate-900\\/55.text-xs.font-medium', text: '3'
    end

    test 'renders strip rank badge with thumb colours at featured size' do
      render_inline(GenrePageTagComponent.new(variant: :rank, label: '1', rank_size: :strip))

      assert_selector 'span.border-slate-400\\/50.bg-slate-900\\/55.text-sm.font-medium', text: '1'
      assert_selector 'span.h-7'
      assert_no_selector 'span.text-xs'
    end

    test 'rejects unknown rank size' do
      assert_raises(ArgumentError) do
        GenrePageTagComponent.new(variant: :rank, label: '1', rank_size: :huge)
      end
    end

    test 'renders cover stat tags with icons' do
      render_inline(GenrePageTagComponent.new(variant: :stat_views, label: '526'))

      assert_selector 'span.bg-black\\/50 svg', count: 1
      assert_selector 'span .tabular-nums', text: '526'

      render_inline(GenrePageTagComponent.new(variant: :stat_rating, label: '4.3'))

      assert_selector 'span.text-amber-200', text: '4.3'
    end

    test 'renders footer chapters tag' do
      render_inline(GenrePageTagComponent.new(variant: :chapters, label: '252 Розділи'))

      assert_selector 'span.border-slate-500.bg-slate-700\\/80.text-xs', text: '252 Розділи'
      assert_selector 'span.text-slate-200', text: '252 Розділи'
    end

    test 'renders footer status tag' do
      render_inline(GenrePageTagComponent.new(variant: :status, label: 'Покинуто'))

      assert_selector 'span.border-slate-500.bg-slate-800\\/60.text-xs.shrink-0', text: 'Покинуто'
      assert_selector 'span.text-slate-300', text: 'Покинуто'
      assert_no_selector 'span.truncate', text: 'Покинуто'
    end

    test 'renders genre link with dark classes' do
      render_inline(GenrePageTagComponent.new(variant: :genre, label: 'Бойовик', href: '/fictions/genres/action'))

      assert_selector 'a.border-slate-500\\/45.bg-slate-800\\/85.text-slate-200.text-xs', text: 'Бойовик'
    end

    test 'renders adult genre link with warning icon' do
      render_inline(GenrePageTagComponent.new(variant: :adult, label: 'BL', href: '/fictions/genres/bl'))

      assert_selector 'a.bg-rose-500\\/15.text-xs', text: 'BL'
      assert_selector 'a svg[aria-hidden="true"]'
    end

    test 'renders sixteen rating as amber span without link' do
      render_inline(GenrePageTagComponent.new(variant: :sixteen, label: '16+'))

      assert_selector 'span.bg-amber-500\\/15.text-xs', text: '16+'
      assert_selector 'span svg[aria-hidden="true"]'
      assert_no_selector 'a'
    end

    test 'renders eighteen rating with rose classes' do
      render_inline(GenrePageTagComponent.new(variant: :eighteen, label: '18+'))

      assert_selector 'span.bg-rose-500\\/15.text-xs', text: '18+'
      assert_selector 'span svg[aria-hidden="true"]'
    end

    test 'rejects unknown variant' do
      assert_raises(ArgumentError) do
        GenrePageTagComponent.new(variant: :unknown, label: 'x')
      end
    end
  end
end
