# frozen_string_literal: true

require 'test_helper'
require_relative 'concerns/downloads_fiction_epub_test_case'

# A whole-fiction build is shared, so it never takes one of the reader's own MAX_IN_FLIGHT_PER_USER slots; the
# separate shared cap protects the worker instead.
class DownloadsFictionEpubInFlightTest < ActionDispatch::IntegrationTest
  include DownloadsFictionEpubTestCase

  setup do
    EpubExportRequest::MAX_IN_FLIGHT_PER_USER.times do |index|
      EpubExportRequest.create!(user: @user, rich_text_ids: [900_000 + index], status: :queued,
                                volume_title: "Том #{index}")
    end
  end

  test 'a reader at the personal limit can still start a whole-fiction build' do
    assert_difference('EpubExportRequest.shared.count') { request_fiction_epub }

    assert_response :accepted
  end

  test 'a whole-fiction build does not count toward the personal limit' do
    request_fiction_epub

    assert_equal EpubExportRequest::MAX_IN_FLIGHT_PER_USER,
                 EpubExportRequest.where(user: @user, status: %i[queued processing]).count
  end

  test 'a personal export is still held back at the limit even after a whole-fiction build' do
    request_fiction_epub
    get epub_download_path(id: @rich_text), headers: json_headers

    assert_response :too_many_requests
  end
end
