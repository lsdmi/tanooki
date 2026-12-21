# frozen_string_literal: true

require 'test_helper'

module Fictions
  class HeroBandCoverGalleryTest < ViewComponentTestCase
    setup do
      @fiction = fictions(:one)
      @user = users(:user_one)
    end

    test 'gallery keeps the main cover and the extra cover without a backdrop copy' do
      @fiction.cover.attach(valid_cover_upload)
      FictionCover.create!(fiction: @fiction, position: 0, image: valid_cover_upload)

      render_inline(HeroBandComponent.new(fiction: @fiction, presenter: FictionShowPresenter.new(@fiction, @user),
                                          user: @user))

      assert_no_selector '[class*="blur-3xl"]', visible: :all
      assert_selector '[data-cover-gallery-target="slide"] picture img', count: 2, visible: :all
    end
  end
end
