# frozen_string_literal: true

require 'test_helper'

class StudioEpubExportsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test 'studio epub section renders at its URL and does not rely on the session' do
    sign_in users(:user_one)

    get studio_section_path(section: 'exports')

    assert_response :success
    assert_select '#epub_exports-tab[aria-current=page]'
    assert_nil session[:studio_tab]
  end

  test 'studio epub tab shows only current user exports for regular user' do
    user = users(:user_two)
    create_epub_export(user, 'own.epub')
    create_epub_export(users(:user_one), 'other.epub')
    sign_in user

    get studio_index_path(tab: 'epub_exports')

    assert_response :success
    assert_includes response.body, 'own'
    assert_not_includes response.body, 'other.epub'
  end

  test 'studio epub empty state points to the catalog and how-to open' do
    sign_in users(:user_two)

    get studio_index_path(tab: 'epub_exports')

    assert_response :success
    assert_select 'a[href=?]', fictions_path, text: 'До каталогу творів'
    assert_select 'details summary', text: 'Як відкрити EPUB'
  end

  test 'studio epub tab shows all exports for admin' do
    admin = users(:user_one)
    create_epub_export(admin, 'own.epub')
    create_epub_export(users(:user_two), 'other.epub')
    sign_in admin

    get studio_index_path(tab: 'epub_exports')

    assert_response :success
    assert_includes response.body, 'own'
    assert_includes response.body, 'other'
  end

  private

  def create_epub_export(user, filename)
    EpubExportRequest.create!(
      user:,
      rich_text_ids: [action_text_rich_texts(:rich_text_four).id],
      status: :ready,
      filename:
    )
  end
end
