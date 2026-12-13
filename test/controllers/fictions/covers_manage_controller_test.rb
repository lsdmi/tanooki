# frozen_string_literal: true

require 'test_helper'

class FictionsCoversManageControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    ActionController::Base.cache_store.clear
    @fiction = fictions(:two)
    @editor = users(:user_one)
    @reader = users('user_101')
    @fiction.cover.attach(fixture_file_upload('cover_valid.webp', 'image/webp'))
    sign_in @editor
  end

  test 'an editor cannot move a cover onto a volume another cover already holds' do
    create_chapter(volume_number: 1, number: 1)
    create_chapter(volume_number: 2, number: 2)
    FictionCover.create!(fiction: @fiction, volume_number: 1, position: 0, image: webp_upload)
    second = FictionCover.create!(fiction: @fiction, volume_number: 2, position: 1, image: webp_upload)

    patch fiction_cover_path(@fiction, second, format: :turbo_stream), params: { fiction_cover: { volume_number: 1 } }

    assert_response :unprocessable_content
    assert_equal 2, second.reload.volume_number
  end

  test 'an edit cannot replace the image of an extra cover' do
    cover = FictionCover.create!(fiction: @fiction, position: 0, image: webp_upload)
    blob_id = cover.image.blob_id

    patch fiction_cover_path(@fiction, cover, format: :turbo_stream), params: { fiction_cover: { image: webp_upload } }

    assert_equal blob_id, cover.reload.image.blob_id
  end

  test 'promote swaps the primary cover with the extra one' do
    cover = FictionCover.create!(fiction: @fiction, position: 0, image: named_upload('extra.webp'))

    post promote_fiction_cover_path(@fiction, cover, format: :turbo_stream)

    assert_response :success
    assert_equal 'extra.webp', @fiction.reload.cover.filename.to_s
    assert_equal 'cover_valid.webp', cover.reload.image.filename.to_s
  end

  test 'an editor removes an extra cover' do
    cover = FictionCover.create!(fiction: @fiction, position: 0, image: webp_upload)

    assert_difference('FictionCover.count', -1) do
      delete fiction_cover_path(@fiction, cover, format: :turbo_stream)
    end

    assert_response :success
  end

  test 'a reader cannot remove an extra cover' do
    cover = FictionCover.create!(fiction: @fiction, position: 0, image: named_upload('extra.webp'))
    sign_out @editor
    sign_in @reader

    assert_no_difference('FictionCover.count') do
      delete fiction_cover_path(@fiction, cover)
    end
    assert_redirected_to root_path
  end

  test 'a reader cannot promote an extra cover' do
    cover = FictionCover.create!(fiction: @fiction, position: 0, image: named_upload('extra.webp'))
    sign_out @editor
    sign_in @reader

    post promote_fiction_cover_path(@fiction, cover)

    assert_redirected_to root_path
    assert_equal 'cover_valid.webp', @fiction.reload.cover.filename.to_s
  end

  private

  def webp_upload
    fixture_file_upload('cover_valid.webp', 'image/webp')
  end

  def named_upload(filename)
    { io: file_fixture('cover_valid.webp').open, filename:, content_type: 'image/webp' }
  end

  def create_chapter(volume_number:, number:)
    @fiction.chapters.create!(
      title: "Розділ #{number}", number:, volume_number:,
      content: "<p>#{'Текст розділу для перевірки тому. ' * 20}</p>",
      user: @editor, scanlator_ids: [scanlators(:one).id]
    )
  end
end
