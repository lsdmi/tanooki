# frozen_string_literal: true

require 'test_helper'

class FictionsShowcaseParamsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @fiction = fictions(:one)
    ScanlatorUser.create!(user: users(:user_two), scanlator: scanlators(:one))
    sign_in users(:user_two)
  end

  test 'team cannot replace the banner through the fiction form' do
    banner_blob_id = @fiction.banner.blob.id

    patch fiction_url(@fiction), params: {
      fiction: { scanlator_ids: [1], title: @fiction.title, banner: showcase_banner_upload }
    }

    assert_redirected_to fiction_path(@fiction)
    assert_equal banner_blob_id, @fiction.reload.banner.blob.id
  end

  test 'team cannot change the short description through the fiction form' do
    short_description = @fiction.short_description

    patch fiction_url(@fiction), params: {
      fiction: {
        scanlator_ids: [1],
        title: @fiction.title,
        short_description: 'Новий короткий опис, якого форма вже не приймає.'
      }
    }

    assert_redirected_to fiction_path(@fiction)
    assert_equal short_description, @fiction.reload.short_description
  end
end
