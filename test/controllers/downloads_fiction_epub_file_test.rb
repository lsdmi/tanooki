# frozen_string_literal: true

require 'test_helper'
require_relative 'concerns/downloads_fiction_epub_test_case'

class DownloadsFictionEpubFileTest < ActionDispatch::IntegrationTest
  include DownloadsFictionEpubTestCase

  setup do
    @export = ready_shared_export
    sign_in users(:user_two)
  end

  test 'any signed-in reader can poll a shared build' do
    get epub_export_status_downloads_path(token: @export.token), headers: json_headers

    assert_equal 'ready', response.parsed_body['status']
  end

  test 'any signed-in reader can download a shared file' do
    get epub_export_file_downloads_path(token: @export.token)

    assert_match %r{/rails/active_storage/}, response.location
  end

  test 'a shared file stops being served once a team switches conversion off' do
    scanlators(:one).update_columns(convertable: false)

    get epub_export_file_downloads_path(token: @export.token)

    assert_forbidden_redirect
  end

  test 'a shared file stops being served once the fiction is licensed' do
    @fiction.update_columns(licensed_at: 1.day.ago, license_publisher: 'Видавництво Тест')

    get epub_export_file_downloads_path(token: @export.token)

    assert_forbidden_redirect
  end

  test 'a shared file stops being served once the fiction is no longer finished' do
    @fiction.update_columns(completed_at: nil)

    get epub_export_file_downloads_path(token: @export.token)

    assert_forbidden_redirect
  end

  test 'a personal export is still private to its owner' do
    personal = EpubExportRequest.create!(user: @user, rich_text_ids: [@rich_text.id], status: :queued)

    get epub_export_status_downloads_path(token: personal.token), headers: json_headers

    assert_redirected_to root_path
  end
end
