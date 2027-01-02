# frozen_string_literal: true

require 'test_helper'

class AiTranslationListFilterTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @fiction = fictions(:one)
    @reader = users(:user_two)
    @reader.update!(hide_ai_translations: true)
    sign_in @reader
  end

  test 'an AI-only work leaves discovery lists and stays on its own page' do
    fiction_scanlators(:one).update!(ai_assist: 'assisted')

    get alphabetical_fictions_path

    assert_select 'a[href=?]', fiction_path(@fiction), count: 0

    get fiction_path(@fiction)

    assert_response :success
    assert_select 'h1', text: @fiction.title
  end

  test 'a work with an unspecified second team stays in the catalog' do
    fiction_scanlators(:one).update!(ai_assist: 'assisted')
    FictionScanlator.create!(fiction: @fiction, scanlator: scanlators(:two))

    get alphabetical_fictions_path

    assert_select 'a[href=?]', fiction_path(@fiction)
  end

  test 'search post-filters an AI-only work after the query' do
    fiction_scanlators(:one).update!(ai_assist: 'assisted')

    Fictions::Search.stub(:ids, ->(_q, **) { [@fiction.id] }) do
      get alphabetical_fictions_path, params: { q: @fiction.title }
    end

    assert_select 'a[href=?]', fiction_path(@fiction), count: 0
  end

  test 'overlay search also drops an AI-only work' do
    fiction_scanlators(:one).update!(ai_assist: 'assisted')
    Search::SuggestionsController::RESULT_CACHE.clear

    Fictions::Search.stub(:ids, ->(_q, **) { [@fiction.id] }) do
      get search_suggestions_path(q: @fiction.title.first(4))
    end

    assert_not_includes response.body, @fiction.title
    assert_includes response.body, I18n.t('content_filters.some_hidden')
    assert_select 'a[href=?][data-turbo-frame=_top]',
                  studio_section_path(section: 'settings', anchor: 'content'),
                  text: I18n.t('content_filters.change')
  end

  test 'the flag off leaves an AI-only work in the catalog' do
    fiction_scanlators(:one).update!(ai_assist: 'assisted')
    @reader.update!(hide_ai_translations: false)

    get alphabetical_fictions_path

    assert_select 'a[href=?]', fiction_path(@fiction)
  end

  test 'a guest still sees an AI-only work in the catalog' do
    fiction_scanlators(:one).update!(ai_assist: 'assisted')
    sign_out @reader

    get alphabetical_fictions_path

    assert_select 'a[href=?]', fiction_path(@fiction)
  end
end
