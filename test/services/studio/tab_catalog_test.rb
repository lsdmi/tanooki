# frozen_string_literal: true

require 'test_helper'

module Studio
  class TabCatalogTest < ActiveSupport::TestCase
    test 'normalize_tab_id falls back to blogs for unknown ids' do
      assert_equal 'blogs', TabCatalog.normalize_tab_id('not-a-tab')
    end

    test 'tab_for_section maps public slugs to internal tab ids' do
      assert_equal 'writings', TabCatalog.tab_for_section('works')
      assert_equal 'notifications', TabCatalog.tab_for_section('inbox')
      assert_nil TabCatalog.tab_for_section('nope')
    end

    test 'section_for_tab round-trips with tab_for_section' do
      TabCatalog.section_slugs.each do |slug|
        assert_equal slug, TabCatalog.section_for_tab(TabCatalog.tab_for_section(slug))
      end
    end

    test 'partial_for maps known tab ids to partial paths' do
      assert_equal 'studio/tabs/pokemons', TabCatalog.partial_for('pokemons')
      assert_equal 'studio/tabs/blogs', TabCatalog.partial_for('nope')
    end
  end
end
