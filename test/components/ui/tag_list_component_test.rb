# frozen_string_literal: true

require 'test_helper'

module Ui
  class TagListComponentTest < ViewComponentTestCase
    test 'renders nothing when labels empty' do
      render_inline(TagListComponent.new(labels: []))

      assert_no_selector 'a, span'
    end

    test 'renders tags with href builder' do
      render_inline(
        TagListComponent.new(
          labels: %w[аніме fantasy],
          variant: :keyword,
          href_builder: ->(label) { "/search?q=#{label}" },
          current_label: 'аніме'
        )
      )

      assert_selector 'a', count: 2
      assert_selector 'a.bg-brand', count: 1
      assert_selector 'a.border-line-strong', count: 1
    end

    test 'passes counts to tags' do
      render_inline(
        TagListComponent.new(
          labels: %w[аніме empty],
          counts: { 'аніме' => 12, 'empty' => 0 }
        )
      )

      assert_selector 'span', text: '12'
      assert_no_selector 'span', text: '0'
    end

    test 'uses adult variant for explicit genres when variant is genre' do
      render_inline(
        TagListComponent.new(
          labels: %w[BL Драма],
          variant: :genre,
          genre_slugs: { 'BL' => 'bl', 'Драма' => 'drama' },
          href_builder: ->(label) { "/fictions/genres/#{label}" }
        )
      )

      assert_selector 'a.bg-rose-500\\/15', text: 'BL'
      assert_selector 'a.bg-rose-500\\/15 svg'
      assert_selector 'a.border-line-strong', text: 'Драма'
    end

    test 'html gap class replaces the default gap-2' do
      render_inline(TagListComponent.new(labels: %w[аніме], html: { class: 'gap-1' }))

      assert_selector 'div.gap-1'
      assert_no_selector 'div.gap-2'
    end

    test 'compact_max hides overflow pills below lg and adds a counter' do
      render_inline(
        TagListComponent.new(
          labels: %w[Бойовик Ісекай],
          variant: :genre,
          compact_max: 1,
          href_builder: ->(label) { "/genres/#{label}" }
        )
      )

      assert_selector 'a:not(.max-lg\\:hidden)', text: 'Бойовик'
      assert_selector 'a.max-lg\\:hidden', text: 'Ісекай'
      assert_selector 'span.lg\\:hidden', text: '+1'
    end

    test 'compact_max_sm hides the third pill below sm' do
      render_inline(
        TagListComponent.new(
          labels: %w[Бойовик Ісекай Фентезі],
          variant: :genre,
          compact_max: 3,
          compact_max_sm: 2,
          href_builder: ->(label) { "/genres/#{label}" }
        )
      )

      assert_selector 'a:not(.max-sm\\:hidden):not(.max-lg\\:hidden)', text: 'Бойовик'
      assert_selector 'a.max-sm\\:hidden', text: 'Фентезі'
      assert_selector 'span.sm\\:hidden', text: '+1'
    end

    test 'compact_max_sm does not show the lg overflow counter' do
      render_inline(
        TagListComponent.new(
          labels: %w[Бойовик Ісекай Фентезі],
          variant: :genre,
          compact_max: 3,
          compact_max_sm: 2,
          href_builder: ->(label) { "/genres/#{label}" }
        )
      )

      assert_selector 'a:not(.max-sm\\:hidden):not(.max-lg\\:hidden)', text: 'Ісекай'
      assert_no_selector 'span.lg\\:hidden'
    end

    test 'renders overflow tag when max exceeded' do
      render_inline(
        TagListComponent.new(
          labels: %w[one two three four five],
          variant: :keyword,
          max: 3,
          href_builder: ->(label) { "/search?q=#{label}" }
        )
      )

      assert_selector 'a', count: 3
      assert_selector 'span', text: '+2'
    end
  end
end
