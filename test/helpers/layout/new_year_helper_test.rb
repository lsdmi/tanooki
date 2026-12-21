# frozen_string_literal: true

require 'test_helper'

module Layout
  class NewYearHelperTest < ActionView::TestCase
    include NewYearHelper
    include PageContextHelper
    include AdultContentHelper

    setup do
      @controller = ApplicationController.new
      @request = ActionDispatch::TestRequest.create
      @controller.request = @request
    end

    test 'season covers mid-December through mid-January' do
      assert new_year_season?(Date.new(2026, 12, 15))
      assert new_year_season?(Date.new(2026, 12, 31))
      assert new_year_season?(Date.new(2027, 1, 14))
    end

    test 'season stays off outside mid-December through mid-January' do
      assert_not new_year_season?(Date.new(2026, 12, 14))
      assert_not new_year_season?(Date.new(2027, 1, 15))
      assert_not new_year_season?(Date.new(2026, 7, 1))
    end

    test 'browse pages show the atmosphere in season' do
      assign_controller(:fictions, :index)

      travel_to Time.zone.local(2026, 12, 20, 12) do
        assert_predicate self, :new_year_atmosphere?
      end
    end

    test 'chapter reader stays free of the atmosphere' do
      assign_controller(:chapters, :show)

      travel_to Time.zone.local(2026, 12, 20, 12) do
        assert_not_predicate self, :new_year_atmosphere?
      end
    end

    test 'browse pages stay plain outside the season' do
      assign_controller(:home, :index)

      travel_to Time.zone.local(2026, 7, 2, 12) do
        assert_not_predicate self, :new_year_atmosphere?
      end
    end

    private

    def assign_controller(name, action)
      @controller.define_singleton_method(:controller_name) { name.to_s }
      @controller.define_singleton_method(:controller_path) { name.to_s }
      @controller.define_singleton_method(:action_name) { action.to_s }
    end
  end
end
