# frozen_string_literal: true

require 'test_helper'

class FictionsCoversUpdateControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    ActionController::Base.cache_store.clear
    @fiction = fictions(:two)
    sign_in users(:user_one)
  end

  test 'an editor changes the caption of an extra cover' do
    cover = FictionCover.create!(fiction: @fiction, volume_number: nil, position: 0,
                                 image: fixture_file_upload('cover_valid.webp', 'image/webp'))

    patch fiction_cover_path(@fiction, cover, format: :turbo_stream),
          params: { fiction_cover: { caption: 'Новий підпис' } }

    assert_response :success
    assert_equal 'Новий підпис', cover.reload.caption
  end

  test 'the edit form in the list offers the caption field' do
    FictionCover.create!(fiction: @fiction, volume_number: nil, position: 0,
                         image: fixture_file_upload('cover_valid.webp', 'image/webp'))

    get edit_fiction_path(@fiction)

    assert_includes response.body, 'fiction_cover[caption]'
  end
end
