# frozen_string_literal: true

require 'test_helper'
require_relative 'concerns/downloads_fiction_epub_test_case'

class DownloadsFictionEpubTest < ActionDispatch::IntegrationTest
  include DownloadsFictionEpubTestCase

  test 'requires login' do
    sign_out @user

    assert_no_difference('EpubExportRequest.count') { request_fiction_epub }

    assert_response :unauthorized
  end

  test 'queues one shared build and enqueues its job' do
    enqueued_id = nil

    assert_difference('EpubExportRequest.count') { enqueued_id = request_fiction_epub }

    assert_response :accepted
    assert_equal EpubExportRequest.last.id, enqueued_id
  end

  test 'the shared build has no user and the chapters computed on the server' do
    request_fiction_epub(params: { chapter_ids: [999], rich_text_ids: [999] })
    export = EpubExportRequest.last

    assert_predicate export, :shared?
    assert_nil export.user_id
    assert_equal [3, 4], export.rich_text_ids
  end

  test 'the response points at the status of the shared build' do
    request_fiction_epub

    assert_includes response.parsed_body['status_url'], EpubExportRequest.last.token
  end

  test 'accepts the fiction id as well as the slug' do
    enqueue_with_stub { get epub_fiction_downloads_path(fiction_id: @fiction.id), headers: json_headers }

    assert_response :accepted
  end

  test 'a second reader joins the build in flight without a new job' do
    request_fiction_epub
    sign_in users(:user_two)

    assert_no_difference('EpubExportRequest.count') do
      Books::GenerateEpubJob.stub(:perform_later, ->(*) { flunk 'must join, not enqueue' }) do
        get epub_fiction_downloads_path(fiction_id: @fiction.slug), headers: json_headers
      end
    end

    assert_includes response.parsed_body['status_url'], EpubExportRequest.last.token
  end

  test 'a ready file is served to another reader straight away' do
    export = ready_shared_export
    sign_in users(:user_two)

    assert_no_difference('EpubExportRequest.count') do
      get epub_fiction_downloads_path(fiction_id: @fiction.slug), headers: json_headers
    end

    assert_cached_epub_enqueue_response(export)
  end

  test 'an unfinished fiction is refused' do
    @fiction.update_columns(completed_at: nil)

    assert_no_difference('EpubExportRequest.count') { request_fiction_epub }

    assert_forbidden_redirect
  end

  test 'a team that switched conversion off refuses the whole fiction' do
    scanlators(:one).update_columns(convertable: false)

    assert_no_difference('EpubExportRequest.count') { request_fiction_epub }

    assert_forbidden_redirect
  end

  test 'a licensed fiction is refused' do
    @fiction.update_columns(licensed_at: 1.day.ago, license_publisher: 'Видавництво Тест')

    assert_no_difference('EpubExportRequest.count') { request_fiction_epub }

    assert_forbidden_redirect
  end

  test 'a saturated worker makes the reader wait' do
    EpubExportRequest::MAX_IN_FLIGHT_SHARED.times do |index|
      EpubExportRequest.create!(fiction_id: 999, rich_text_ids: [900_000 + index],
                                content_fingerprint: "filler-#{index}", status: :queued)
    end

    assert_no_difference('EpubExportRequest.count') { request_fiction_epub }

    assert_response :too_many_requests
  end

  test 'a failed enqueue does not leave a build that every reader would join' do
    Books::GenerateEpubJob.stub(:perform_later, ->(*) { raise 'queue down' }) do
      get epub_fiction_downloads_path(fiction_id: @fiction.slug), headers: json_headers
    end

    assert_predicate EpubExportRequest.last, :failed?
  end
end
