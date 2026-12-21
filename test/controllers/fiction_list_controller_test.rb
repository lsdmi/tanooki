# frozen_string_literal: true

require 'test_helper'

class FictionListsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test 'should get alphabetical' do
    get alphabetical_fictions_url

    assert_response :success
    assert_template :alphabetical
  end

  test 'should get alphabetical with only_finished param' do
    get alphabetical_fictions_url, params: { only_finished: 'on' }

    assert_response :success
    assert_template :alphabetical
  end

  test 'should respond with turbo stream format' do
    get alphabetical_fictions_url(format: :turbo_stream)

    assert_response :success
    assert_match(/turbo-stream/, @response.media_type)
  end

  test 'alphabetical default hides eighteen until the filter is on' do
    get alphabetical_fictions_url

    assert_response :success
    assert_select 'a[href=?]', fiction_path(fictions(:two))
    assert_select 'a[href=?]', fiction_path(fictions(:eighteen)), count: 0
  end

  test 'alphabetical include_eighteen shows eighteen works' do
    get alphabetical_fictions_url, params: { include_eighteen: '1' }

    assert_response :success
    assert_select 'a[href=?]', fiction_path(fictions(:eighteen))
    assert_select 'input[name=include_eighteen][checked]'
  end

  test 'alphabetical still accepts legacy adult_content param' do
    get alphabetical_fictions_url, params: { adult_content: '1' }

    assert_response :success
    assert_select 'a[href=?]', fiction_path(fictions(:eighteen))
    assert_select 'input[name=include_eighteen][checked]'
  end

  test 'alphabetical filter label asks to show eighteen' do
    get alphabetical_fictions_url

    assert_select 'label', text: /Показувати 18\+/
  end

  test 'filter apply remembers include_eighteen in the session' do
    get alphabetical_fictions_url, params: { filters_applied: '1', include_eighteen: '1' }

    assert session[:catalog_include_eighteen]
    assert_select 'a[href=?]', fiction_path(fictions(:eighteen))
  end

  test 'bare alphabetical visit reuses the session preference' do
    get alphabetical_fictions_url, params: { filters_applied: '1', include_eighteen: '1' }
    get alphabetical_fictions_url

    assert_select 'a[href=?]', fiction_path(fictions(:eighteen))
    assert_select 'input[name=include_eighteen][checked]'
  end

  test 'filter apply can clear the remembered preference' do
    get alphabetical_fictions_url, params: { filters_applied: '1', include_eighteen: '1' }
    get alphabetical_fictions_url, params: { filters_applied: '1' }

    assert_not session[:catalog_include_eighteen]
    assert_select 'a[href=?]', fiction_path(fictions(:eighteen)), count: 0
  end

  test 'alphabetical filters drawer opens from the toolbar' do
    get alphabetical_fictions_url

    assert_select '[data-controller~=catalog-filters]'
    assert_select '#catalog-filters-panel[data-catalog-filters-target=panel]'
    assert_select 'button[data-action="click->catalog-filters#open"]'
  end

  test 'alphabetical pagination scrolls the catalog list back into view' do
    get alphabetical_fictions_url

    assert_select '[data-controller~=catalog-pagination-scroll]'
  end

  test 'alphabetical filters drawer lists filter fields' do
    get alphabetical_fictions_url

    assert_select '#catalog-filters-panel input[name=only_new]'
    assert_select '#catalog-filters-panel input[name=genre]', minimum: 1
  end

  test 'alphabetical prioritizes the first covers and lazy-loads the rest' do
    get alphabetical_fictions_url, params: { include_eighteen: '1' }

    assert_select 'img[fetchpriority=high]', minimum: 1
    assert_select 'img[loading=lazy]', minimum: 1
    assert_select 'source[sizes]', minimum: 1
  end

  test 'alphabetical uses storage catalog title and description' do
    get alphabetical_fictions_url

    assert_select 'title', text: /Сховище/
    assert_select 'meta[name=description][content*=?]', 'Сховище'
  end

  test 'alphabetical embeds CollectionPage ItemList json-ld' do
    get alphabetical_fictions_url

    assert_match(/"@type":"CollectionPage"/, response.body)
    assert_match(/"@type":"ItemList"/, response.body)
  end

  test 'alphabetical catalog omits cover age badges' do
    get alphabetical_fictions_url, params: { include_eighteen: '1' }

    assert_select 'article a[href=?]', fiction_path(fictions(:two))
    assert_select 'article span', text: FictionContentRating::SIXTEEN_LABEL, count: 0
    assert_select 'article span', text: FictionContentRating::EIGHTEEN_LABEL, count: 0
  end

  test 'signed-in readers also use the session preference' do
    sign_in users(:user_two)

    get alphabetical_fictions_url, params: { filters_applied: '1', include_eighteen: '1' }

    assert session[:catalog_include_eighteen]

    get alphabetical_fictions_url

    assert_select 'a[href=?]', fiction_path(fictions(:eighteen))
  end
end
