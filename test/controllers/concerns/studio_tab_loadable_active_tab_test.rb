# frozen_string_literal: true

require 'test_helper'
require_relative 'studio_tab_loadable_test_support'

class StudioTabLoadableActiveTabTest < ActiveSupport::TestCase
  setup do
    @user = users(:user_one)
    @harness = StudioTabLoadableHarness.new(@user)
  end

  test 'set_active_tab maps the section slug to its tab' do
    @harness.params = ActionController::Parameters.new(section: 'inbox')
    @harness.send(:set_active_tab)

    assert_equal 'notifications', @harness.instance_variable_get(:@active_tab)
  end

  test 'section slug wins over a legacy tab param' do
    @harness.params = ActionController::Parameters.new(section: 'teams', tab: 'profile')
    @harness.send(:set_active_tab)

    assert_equal 'teams', @harness.instance_variable_get(:@active_tab)
  end

  test 'set_active_tab uses the legacy tab param when no section is given' do
    @harness.params = ActionController::Parameters.new(tab: 'teams')
    @harness.send(:set_active_tab)

    assert_equal 'teams', @harness.instance_variable_get(:@active_tab)
  end

  test 'set_active_tab defaults to the works list without section or tab' do
    @harness.params = ActionController::Parameters.new({})
    @harness.send(:set_active_tab)

    assert_equal 'writings', @harness.instance_variable_get(:@active_tab)
  end

  test 'set_active_tab normalizes unknown tab id to blogs' do
    @harness.params = ActionController::Parameters.new(tab: 'not-a-real-tab')
    @harness.send(:set_active_tab)

    assert_equal 'blogs', @harness.instance_variable_get(:@active_tab)
  end
end
