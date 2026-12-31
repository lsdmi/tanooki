# frozen_string_literal: true

require 'test_helper'

module Layout
  class TurboFrameFlashHelperTest < ActionView::TestCase
    include TurboFrameFlashHelper

    setup do
      @turbo_frame_request_id = 'tab-content'
    end

    test 'reload is off when the frame response has no flash toast' do
      assert_not turbo_frame_flash_reload?
    end

    test 'reload is on when a frame response carries a notice' do
      flash[:notice] = I18n.t('studio.shop.items.ads_free.purchased')

      assert_predicate self, :turbo_frame_flash_reload?
    end

    test 'reload is off on a full page even with a notice' do
      @turbo_frame_request_id = nil
      flash[:notice] = I18n.t('studio.shop.items.ads_free.purchased')

      assert_not turbo_frame_flash_reload?
    end

    test 'reload is on when a frame response carries an error' do
      flash[:error] = I18n.t('errors.too_many_requests')

      assert_predicate self, :turbo_frame_flash_reload?
    end

    private

    attr_reader :turbo_frame_request_id
  end
end
