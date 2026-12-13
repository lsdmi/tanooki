# frozen_string_literal: true

require 'test_helper'

class FictionsCoversControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    ActionController::Base.cache_store.clear
    @fiction = fictions(:two)
    @editor = users(:user_one)
    @reader = users('user_101')
    @fiction.cover.attach(fixture_file_upload('cover_valid.webp', 'image/webp'))
    sign_in @editor
  end

  test 'a guest is sent to login and nothing is added' do
    sign_out @editor

    assert_no_difference('FictionCover.count') do
      post fiction_covers_path(@fiction), params: { fiction_cover: { image: webp_upload } }
    end

    assert_redirected_to new_user_session_path
  end

  test 'a reader who cannot edit the fiction is redirected to root' do
    sign_out @editor
    sign_in @reader

    assert_no_difference('FictionCover.count') do
      post fiction_covers_path(@fiction), params: { fiction_cover: { image: webp_upload } }
    end

    assert_redirected_to root_path
  end

  test 'an editor adds an extra cover without a volume' do
    assert_difference('FictionCover.count', 1) do
      post fiction_covers_path(@fiction, format: :turbo_stream), params: { fiction_cover: { image: webp_upload } }
    end

    assert_response :success
    assert_includes response.body, %(target="fiction_covers")
  end

  test 'a file that is not an image is refused with an alert and nothing is saved' do
    upload = fixture_file_upload('markdown/claude_translation.md', 'text/plain')

    assert_no_difference('FictionCover.count') do
      post fiction_covers_path(@fiction, format: :turbo_stream), params: { fiction_cover: { image: upload } }
    end

    assert_response :unprocessable_content
    assert_includes response.body, 'fiction_cover_errors'
  end

  test 'a successful add resets the add form' do
    post fiction_covers_path(@fiction, format: :turbo_stream), params: { fiction_cover: { image: webp_upload } }

    assert_includes response.body, %(target="fiction_cover_form")
  end

  private

  def webp_upload
    fixture_file_upload('cover_valid.webp', 'image/webp')
  end
end
