# frozen_string_literal: true

require 'test_helper'

module Layout
  class LazyBackgroundHelperTest < ActionView::TestCase
    include LazyBackgroundHelper

    test 'decoration_small_filename inserts sm before the extension' do
      assert_equal 'annual_awards_background-sm.webp', decoration_small_filename('annual_awards_background.webp')
    end

    test 'eager_decoration_background inlines the background image' do
      attrs = eager_decoration_background('annual_awards_background.webp', html_class: 'awards-bg')

      assert_equal 'awards-bg', attrs[:class]
      assert_includes attrs[:style], 'annual_awards_background'
    end

    test 'eager_decoration_background forwards extra html attributes' do
      attrs = eager_decoration_background('annual_awards_background.webp', html_class: 'x', aria: { hidden: true })

      assert_equal({ hidden: true }, attrs[:aria])
    end
  end
end
