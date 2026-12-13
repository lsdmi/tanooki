# frozen_string_literal: true

require 'test_helper'

module Fictions
  class HeroBandCoverGalleryTest < ViewComponentTestCase
    setup do
      @fiction = fictions(:one)
      @user = users(:user_one)
    end

    test 'backdrop stays the main cover while the gallery has extra covers' do
      @fiction.cover.attach(valid_cover_upload)
      FictionCover.create!(fiction: @fiction, position: 0, image: valid_cover_upload)

      render_inline(HeroBandComponent.new(fiction: @fiction, presenter: FictionShowPresenter.new(@fiction, @user),
                                          user: @user))

      backdrop_src, main_src, extra_src = page.all('picture img', visible: :all).pluck('src')

      assert_equal main_src, backdrop_src
      assert_not_equal main_src, extra_src
    end
  end
end
