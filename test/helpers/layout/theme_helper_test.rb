# frozen_string_literal: true

require 'test_helper'

module Layout
  class ThemeHelperTest < ActionView::TestCase
    include ThemeHelper
    include PageContextHelper
    include AdultContentHelper

    setup do
      @controller = ApplicationController.new
      @request = ActionDispatch::TestRequest.create
      @controller.request = @request
      @cookies = {}
      define_singleton_method(:cookies) { @cookies }
    end

    test 'site pages stay dark by default' do
      assign_controller(:fictions, :index)

      assert_predicate self, :dark_theme?
      assert_equal ThemeHelper::DARK_THEME_COLOR, theme_color
    end

    test 'site pages follow a light theme cookie' do
      assign_controller(:fictions, :index)
      @cookies[:color_theme] = 'light'

      assert_not_predicate self, :dark_theme?
      assert_equal ThemeHelper::LIGHT_THEME_COLOR, theme_color
    end

    test 'reader defaults to dark' do
      assign_controller(:chapters, :show)

      assert_predicate self, :dark_theme?
      assert_equal 'dark', reader_theme
    end

    test 'reader can be light from its own cookie' do
      assign_controller(:chapters, :show)
      @cookies[:reader_theme] = 'light'

      assert_not_predicate self, :dark_theme?
      assert_equal ThemeHelper::READER_LIGHT_THEME_COLOR, theme_color
    end

    test 'site ignores a light reader cookie' do
      assign_controller(:fictions, :show)
      @cookies[:reader_theme] = 'light'

      assert_predicate self, :dark_theme?
    end

    private

    def assign_controller(name, action)
      @controller.define_singleton_method(:controller_name) { name.to_s }
      @controller.define_singleton_method(:controller_path) { name.to_s }
      @controller.define_singleton_method(:action_name) { action.to_s }
    end
  end
end
