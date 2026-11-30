# frozen_string_literal: true

# Whole-fiction EPUB: one shared build per fiction version that every reader joins, not one export per reader.
module DownloadsFictionEpub
  extend ActiveSupport::Concern

  private

  # Past the shared in-flight cap the button gets 429 and retries by itself (epub_download_controller.js).
  def enqueue_fiction_epub_export(eligibility)
    export_request, created = EpubExportRequest.find_or_create_shared_for!(eligibility)
    return render_epub_wait_response unless export_request

    export_request.enqueue_generation! if created
    render_epub_enqueue_response(export_request, cached: !created)
  rescue StandardError
    handle_error
  end

  # A shared file outlives the moment it was built, so a team that switched conversion off or a licence mark
  # added later must still stop the download.
  def shared_export_allowed?(export_request)
    return true unless export_request.shared?

    fiction = export_request.fiction
    fiction.present? && Books::FictionEpubEligibility.new(fiction).eligible?
  end
end
