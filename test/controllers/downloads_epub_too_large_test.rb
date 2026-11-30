# frozen_string_literal: true

require 'test_helper'
require_relative 'concerns/downloads_epub_test_case'

class DownloadsEpubTooLargeTest < ActionDispatch::IntegrationTest
  include DownloadsEpubTestCase

  test 'a too-large export answers JSON 422 with the reader-facing text and queues nothing' do
    assert_no_difference('EpubExportRequest.count') do
      Books::EpubExportLimits.stub(:too_large?, true) { enqueue_multiple_epub_export }
    end

    assert_response :unprocessable_content
    assert_equal I18n.t('downloads.epub_export.too_large'), response.parsed_body['error_message']
  end

  test 'other failures still redirect with the generic error' do
    EpubExportRequest.stub(:reject_if_too_large!, ->(*) { raise 'boom' }) { enqueue_multiple_epub_export }

    assert_redirected_to root_path
  end
end
