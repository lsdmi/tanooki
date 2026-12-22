# frozen_string_literal: true

require 'test_helper'

class FictionsGlossaryEntriesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @fiction = fictions(:two)
    @editor = users(:user_one)
    @reader = users('user_101')
    sign_in @editor
  end

  test 'guest is sent to login' do
    sign_out @editor

    get fiction_glossary_entries_path(@fiction)

    assert_redirected_to new_user_session_path
  end

  test 'reader who cannot edit is redirected to root' do
    sign_out @editor
    sign_in @reader

    get fiction_glossary_entries_path(@fiction)

    assert_redirected_to root_path
  end

  test 'editor opens glossary index' do
    FictionGlossaryEntry.create!(fiction: @fiction, source: 'Bondarev', canonical: 'Бондарєв')

    get fiction_glossary_entries_path(@fiction)

    assert_response :success
    assert_select 'h1', text: I18n.t('fictions.glossary.title')
  end

  test 'glossary index includes manage controls' do
    FictionGlossaryEntry.create!(fiction: @fiction, source: 'Bondarev', canonical: 'Бондарєв')

    get fiction_glossary_entries_path(@fiction)

    assert_select '[data-controller~="glossary-manage"]'
    assert_select '#glossary_filter'
  end

  test 'glossary index shows the entry count' do
    FictionGlossaryEntry.create!(fiction: @fiction, source: 'Bondarev', canonical: 'Бондарєв')

    get fiction_glossary_entries_path(@fiction)

    assert_match I18n.t('fictions.glossary.count', count: 1), response.body
  end

  test 'editor adds a glossary entry' do
    assert_difference('FictionGlossaryEntry.count', 1) do
      post fiction_glossary_entries_path(@fiction), params: {
        fiction_glossary_entry: { source: 'Shin', canonical: 'Шін', note: 'ім’я' }
      }
    end

    assert_redirected_to fiction_glossary_entries_path(@fiction)
    follow_redirect!

    assert_match 'Шін', response.body
  end

  test 'editor updates and removes an entry' do
    entry = FictionGlossaryEntry.create!(fiction: @fiction, source: 'Old', canonical: 'Старе')

    patch fiction_glossary_entry_path(@fiction, entry), params: {
      fiction_glossary_entry: { source: 'Old', canonical: 'Нове', note: '' }
    }

    assert_redirected_to fiction_glossary_entries_path(@fiction)
    assert_equal 'Нове', entry.reload.canonical

    assert_difference('FictionGlossaryEntry.count', -1) do
      delete fiction_glossary_entry_path(@fiction, entry)
    end
  end
end
