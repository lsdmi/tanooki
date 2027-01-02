# frozen_string_literal: true

require 'test_helper'

module Fictions
  class GenresControllerTest < ActionDispatch::IntegrationTest
    include Devise::Test::IntegrationHelpers

    test 'genre page shows its heading without the catalog showcase' do
      genre = genres(:one)

      get fiction_genre_fictions_url(genre.slug)

      assert_response :success
      assert_select 'h1', text: genre.name
      assert_select 'section[aria-label="Вітрина творів"]', count: 0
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

    test 'genre page omits cover ratings and age badges' do
      genre = genres(:one)
      fiction = fictions(:one)
      fiction.update!(content_rating: :sixteen, chapter_count: 2, views: 40)

      get fiction_genre_fictions_url(genre.slug)

      assert_select 'a[href=?]', fiction_path(fiction), text: fiction.title
      assert_select '[aria-label^="Оцінка"]', count: 0
      assert_select '.book-object-cover span', text: '16+', count: 0
    end

    test 'popular ranobe uses the same catalog rail as the fictions index' do
      genre = genres(:one)
      fiction = fictions(:one)
      fiction.update!(chapter_count: 2, views: 40)

      get fiction_genre_fictions_url(genre.slug)

      assert_select '#genre-new-releases', text: /Популярне\s+ранобе/
      assert_select '[aria-labelledby="genre-new-releases"] [data-controller="rail-scroll"]', count: 1
      assert_select '[aria-labelledby="genre-new-releases"] button[aria-label="Наступні: Популярне ранобе"]',
                    count: 1
    end

    test 'popular ranobe rail uses catalog cover cards' do
      genre = genres(:one)
      fiction = fictions(:one)
      fiction.update!(chapter_count: 2, views: 40)

      get fiction_genre_fictions_url(genre.slug)

      assert_select '[aria-labelledby="genre-new-releases"] [aria-label="Популярне ранобе"].overflow-x-auto',
                    count: 1
      assert_select '[aria-labelledby="genre-new-releases"] .fictions-catalog-cover', minimum: 1
      assert_select '[aria-labelledby="genre-new-releases"] .snap-start.w-\\[calc\\(\\(100\\%-2rem\\)\\/2\\.6\\)\\]',
                    minimum: 1
    end

    test 'popular ranobe links to the genre storage list' do
      genre = genres(:one)
      fiction = fictions(:one)
      fiction.update!(chapter_count: 2, views: 40)

      get fiction_genre_fictions_url(genre.slug)

      assert_select "[aria-labelledby='genre-new-releases'] a[href='#{alphabetical_fictions_path(genre: genre.id)}']",
                    text: /Більше/
    end

    test 'new releases heading uses the same quiet style as popular ranobe' do
      genre = genres(:one)
      fictions(:one).update!(chapter_count: 2, views: 40)

      Fictions::Ranker.stub(:most_read_fiction_ids_for_genre, []) do
        get fiction_genre_fictions_url(genre.slug)
      end

      assert_select '#genre-recommended', text: /Нові\s+релізи/
      assert_select 'section[aria-labelledby="genre-recommended"] header span.bg-brand', count: 0
      assert_select 'section[aria-labelledby="genre-new-releases"] header span.bg-brand', count: 0
    end

    test 'new releases links to the genre storage list' do
      genre = genres(:one)
      fictions(:one).update!(chapter_count: 2, views: 40)

      Fictions::Ranker.stub(:most_read_fiction_ids_for_genre, []) do
        get fiction_genre_fictions_url(genre.slug)
      end

      assert_select "[aria-labelledby='genre-recommended'] a[href='#{alphabetical_fictions_path(genre: genre.id)}']",
                    text: /Більше/
    end
  end
end
