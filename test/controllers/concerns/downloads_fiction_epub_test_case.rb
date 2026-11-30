# frozen_string_literal: true

require_relative 'downloads_epub_test_case'

module DownloadsFictionEpubTestCase
  extend ActiveSupport::Concern

  include DownloadsEpubTestCase

  included do
    setup do
      @fiction = fictions(:one)
      @fiction.update_columns(completed_at: 1.day.ago)
    end
  end

  private

  def json_headers
    { 'Accept' => 'application/json' }
  end

  def enqueue_with_stub(&)
    enqueued_id = nil
    Books::GenerateEpubJob.stub(:perform_later, ->(id) { enqueued_id = id }, &)
    enqueued_id
  end

  def request_fiction_epub(params: {})
    enqueue_with_stub do
      get epub_fiction_downloads_path(fiction_id: @fiction.slug, **params), headers: json_headers
    end
  end

  def ready_shared_export
    request_fiction_epub
    export = EpubExportRequest.last
    export.update!(status: :ready, filename: 'book.epub', built_at: Time.current)
    export.file.attach(io: StringIO.new('epub'), filename: 'book.epub', content_type: 'application/epub+zip',
                       identify: false)
    export
  end

  def assert_forbidden_redirect
    assert_redirected_to root_path
    assert_equal I18n.t('downloads.alerts.forbidden'), flash[:alert]
  end
end
