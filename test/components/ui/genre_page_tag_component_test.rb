# frozen_string_literal: true

require 'test_helper'

module Ui
  class GenrePageTagComponentTest < ViewComponentTestCase
    test 'renders featured rank badge' do
      render_inline(GenrePageTagComponent.new(variant: :rank, label: '1', rank_size: :featured))

      assert_selector 'span.border-slate-600\\/55.bg-slate-400\\/45.text-sm.font-medium', text: '1'
      assert_selector 'span.dark\\:border-slate-300\\/45.dark\\:bg-slate-900\\/55.dark\\:text-white'
      assert_selector 'span[aria-label="Місце в рейтингу: 1"]'
    end

    test 'renders thumb rank badge' do
      render_inline(GenrePageTagComponent.new(variant: :rank, label: '3', rank_size: :thumb))

      assert_selector 'span.border-slate-500\\/70.bg-white\\/55.text-xs.font-medium', text: '3'
      assert_selector 'span.dark\\:border-slate-400\\/50.dark\\:bg-slate-900\\/55'
    end

    test 'renders strip rank badge with thumb colours at featured size' do
      render_inline(GenrePageTagComponent.new(variant: :rank, label: '1', rank_size: :strip))

      assert_selector 'span.border-slate-500\\/70.bg-white\\/55.text-sm.font-medium', text: '1'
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

      assert_selector 'span.bg-black\\/40 svg', count: 1
      assert_selector 'span .tabular-nums', text: '526'

      render_inline(GenrePageTagComponent.new(variant: :stat_rating, label: '4.3'))

      assert_selector 'span.text-amber-300', text: '4.3'
    end

    test 'renders footer chapters tag' do
      render_inline(GenrePageTagComponent.new(variant: :chapters, label: '252 Розділи'))

      assert_selector 'span.border-slate-400\\/90.bg-slate-100.text-xs', text: '252 Розділи'
      assert_selector 'span.dark\\:bg-slate-700\\/80.dark\\:text-slate-200', text: '252 Розділи'
    end

    test 'renders footer status tag' do
      render_inline(GenrePageTagComponent.new(variant: :status, label: 'Покинуто'))

      assert_selector 'span.border-slate-300\\/90.bg-slate-50.text-xs.shrink-0', text: 'Покинуто'
      assert_selector 'span.dark\\:text-slate-300', text: 'Покинуто'
      assert_no_selector 'span.truncate', text: 'Покинуто'
    end

    test 'renders genre link with light and dark classes' do
      render_inline(GenrePageTagComponent.new(variant: :genre, label: 'Бойовик', href: '/fictions/genres/action'))

      assert_selector 'a.border-slate-300.bg-white.text-slate-700.text-xs', text: 'Бойовик'
      assert_selector 'a.dark\\:bg-slate-800\\/85.dark\\:text-slate-200'
    end

    test 'renders adult genre link with warning icon' do
      render_inline(GenrePageTagComponent.new(variant: :adult, label: 'BL', href: '/fictions/genres/bl'))

      assert_selector 'a.bg-rose-200.text-xs', text: 'BL'
      assert_selector 'a svg[aria-hidden="true"]'
    end

    test 'renders sixteen rating as amber span without link' do
      render_inline(GenrePageTagComponent.new(variant: :sixteen, label: '16+'))

      assert_selector 'span.bg-amber-200.text-xs', text: '16+'
      assert_selector 'span svg[aria-hidden="true"]'
      assert_no_selector 'a'
    end

    test 'renders eighteen rating with rose classes' do
      render_inline(GenrePageTagComponent.new(variant: :eighteen, label: '18+'))

      assert_selector 'span.bg-rose-200.text-xs', text: '18+'
      assert_selector 'span svg[aria-hidden="true"]'
    end

    test 'rejects unknown variant' do
      assert_raises(ArgumentError) do
        GenrePageTagComponent.new(variant: :unknown, label: 'x')
      end
    end
  end
end
