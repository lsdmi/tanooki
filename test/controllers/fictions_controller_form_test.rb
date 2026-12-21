# frozen_string_literal: true

require 'test_helper'

class FictionsControllerFormTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    sign_in users(:user_one)
    @fiction = fictions(:one)
  end

  test 'should get new' do
    get new_fiction_url

    assert_response :success
    assert_select 'summary', text: /Промо-секція/, count: 0
    assert_select 'textarea[name="fiction[short_description]"]', count: 0
  end

  test 'new fiction form omits the banner upload' do
    get new_fiction_url

    assert_select 'input[name="fiction[banner]"]', count: 0
  end

  test 'should create fiction' do
    assert_difference('Fiction.count') do
      post fictions_url, params: {
        fiction: {
          title: 'New Fiction',
          author: 'New Author',
          description: 'a' * 50,
          cover: valid_cover_upload,
          scanlator_ids: [1],
          user_id: @fiction.user_id
        }
      }
    end

    assert_redirected_to fiction_path('new-fiction')
  end

  test 'should not create fiction with invalid params' do
    assert_no_difference('Fiction.count') do
      post fictions_url, params: { fiction: { title: '', author: '', user_id: @fiction.user_id } }
    end

    assert_response :unprocessable_content
  end

  test 'should get edit' do
    @fiction.stub :cover, ActiveStorage::Attachment.last do
      get edit_fiction_url(@fiction)

      assert_response :success
      assert_select 'summary', text: /Промо-секція/, count: 0
      assert_select 'textarea[name="fiction[short_description]"]', count: 0
    end
  end

  test 'edit fiction form omits the banner upload' do
    @fiction.stub :cover, ActiveStorage::Attachment.last do
      get edit_fiction_url(@fiction)

      assert_select 'input[name="fiction[banner]"]', count: 0
    end
  end

  test 'should update fiction' do
    patch fiction_url(@fiction), params: {
      fiction: {
        scanlator_ids: [1],
        title: 'Updated Title'
      }
    }

    assert_redirected_to fiction_path(@fiction)
    assert_equal 'Updated Title', @fiction.reload.title
  end

  test 'update keeps the existing promo copy and banner' do
    patch fiction_url(@fiction), params: {
      fiction: {
        scanlator_ids: [1],
        title: 'Updated Title'
      }
    }

    @fiction.reload

    assert_equal 'Короткий промо-опис тестового твору для вітрини.', @fiction.short_description
    assert_predicate @fiction.banner, :attached?
  end

  test 'should not update fiction with invalid params' do
    patch fiction_url(@fiction), params: { fiction: { title: '' } }

    assert_response :unprocessable_content
    @fiction.reload

    assert_not_equal '', @fiction.title
  end

  test 'should update fiction with genres' do
    genre_ids = Genre.all.sample(2).map(&:id)
    patch fiction_url(@fiction), params: { fiction: { genre_ids:, scanlator_ids: [1] } }

    assert_redirected_to fiction_path(@fiction)
    assert_equal genre_ids.sort, @fiction.genres.ids.sort
  end
end
