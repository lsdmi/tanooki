# frozen_string_literal: true

require 'test_helper'

class FictionsCoversEditPageTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    ActionController::Base.cache_store.clear
    @fiction = fictions(:two)
    @editor = users(:user_one)
    @fiction.cover.attach(fixture_file_upload('cover_valid.webp', 'image/webp'))
    sign_in @editor
  end

  test 'the edit page shows the extra covers section and the add form to an editor' do
    get edit_fiction_path(@fiction)

    assert_response :success
    assert_includes response.body, 'id="fiction_covers_section"'
    assert_includes response.body, 'id="fiction_cover_form"'
  end

  test 'the volume field is hidden once every volume already has a cover' do
    @fiction.chapters.create!(title: 'Розділ 320', number: 320, volume_number: 1,
                              content: "<p>#{'Текст розділу для перевірки тому. ' * 20}</p>",
                              user: @editor, scanlator_ids: [scanlators(:one).id])
    FictionCover.create!(fiction: @fiction, volume_number: 1, position: 0,
                         image: fixture_file_upload('cover_valid.webp', 'image/webp'))

    get edit_fiction_path(@fiction)

    assert_select '#fiction_cover_form select[name="fiction_cover[volume_number]"]', count: 0
    assert_select '#fiction_covers select[name="fiction_cover[volume_number]"]', count: 1
  end
end
