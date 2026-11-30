# frozen_string_literal: true

require 'test_helper'
require_relative 'concerns/downloads_fiction_epub_test_case'

# The button is hidden past the limits; a stale page that still posts is refused instead of loading the worker.
class DownloadsFictionEpubLimitsTest < ActionDispatch::IntegrationTest
  include DownloadsFictionEpubTestCase

  test 'a fiction over the size limit is refused and nothing is queued' do
    chapters(:one).update_columns(body_bytes: Books::FictionEpubEligibility::MAX_BYTES + 1)

    assert_no_difference('EpubExportRequest.count') { request_fiction_epub }

    assert_forbidden_redirect
  end

  test 'a fiction over the chapter limit is refused and nothing is queued' do
    stub_const(Books::FictionEpubEligibility, :MAX_CHAPTERS, 1) do
      assert_no_difference('EpubExportRequest.count') { request_fiction_epub }
    end

    assert_forbidden_redirect
  end

  test 'a fiction with alternative translations is refused' do
    chapters(:two).update_columns(number: chapters(:one).number)

    assert_no_difference('EpubExportRequest.count') { request_fiction_epub }

    assert_forbidden_redirect
  end

  test 'the kill switch refuses new builds' do
    ENV[Books::FictionEpubEligibility::KILL_SWITCH_ENV] = 'true'

    assert_no_difference('EpubExportRequest.count') { request_fiction_epub }

    assert_forbidden_redirect
  ensure
    ENV.delete(Books::FictionEpubEligibility::KILL_SWITCH_ENV)
  end
end
