# frozen_string_literal: true

require 'test_helper'

module Fictions
  class GenresControllerTest < ActionDispatch::IntegrationTest
    include Devise::Test::IntegrationHelpers

    test 'another genre showcase work redirects without a query param' do
      genre = genres(:one)

      post next_fiction_genre_showcase_fictions_path(genre)

      assert_redirected_to fiction_genre_fictions_path(genre)
      follow_redirect!

      assert_response :success
      assert_no_match(/showcase=/, path)
    end

    test 'previous genre showcase work redirects without a query param' do
      genre = genres(:one)

      post prev_fiction_genre_showcase_fictions_path(genre)

      assert_redirected_to fiction_genre_fictions_path(genre)
      follow_redirect!

      assert_response :success
      assert_no_match(/showcase=/, path)
    end

    test 'should get show for valid genre slug' do
      genre = genres(:one)

      get fiction_genre_fictions_url(genre.slug)

      assert_response :success
      assert_template :show
    end

    test 'show does not render writings promo row' do
      get fiction_genre_fictions_url(genres(:one).slug)

      assert_response :success
      assert_select '.fiction-genre-writings-banner', count: 0
      assert_select '[aria-label="Писальня та сховище"]', count: 0
    end

    test 'should assign genre and skeleton on show' do
      genre = genres(:one)

      get fiction_genre_fictions_url(genre.slug)

      assert_equal genre, assigns(:genre)
      assert_instance_of FictionGenrePageSkeleton, assigns(:skeleton)
    end

    test 'should respond not found for unknown genre slug' do
      get fiction_genre_fictions_url('no-such-genre-slug')

      assert_response :not_found
    end
  end
end
