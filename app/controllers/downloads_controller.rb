# frozen_string_literal: true

# Queues EPUB exports and serves generated files once background generation finishes.
class DownloadsController < ApplicationController
  include DownloadsEpubExportResponses
  include DownloadsFictionEpub

  before_action :authenticate_user!
  before_action :set_epub_export_request, only: %i[epub_export_status epub_export_file]
  before_action :authorize_epub_export_owner!, only: %i[epub_export_status epub_export_file]

  def epub
    rich_text = chapter_rich_text(params[:id])
    return handle_forbidden unless epub_allowed?([rich_text&.record])

    enqueue_epub_export([rich_text.id])
  end

  def epub_multiple
    chapters = requested_chapters
    return handle_forbidden unless epub_allowed?(chapters)

    content_ids = chapter_content_ids(chapters)
    enqueue_epub_export(content_ids, params[:volume_title])
  end

  # The chapter list is computed here, never taken from params: the file is shared by every reader.
  def epub_fiction
    eligibility = Books::FictionEpubEligibility.new(Fiction.friendly.find(params.expect(:fiction_id)))
    return handle_forbidden unless eligibility.eligible?

    enqueue_fiction_epub_export(eligibility)
  end

  def epub_export_status
    @epub_export_request.sync_with_job_status!
    render json: epub_export_status_payload(@epub_export_request)
  end

  def epub_export_file
    return handle_forbidden unless @epub_export_request.downloadable? && shared_export_allowed?(@epub_export_request)

    redirect_to rails_blob_path(@epub_export_request.file, disposition: :attachment)
  end

  private

  def chapter_rich_text(id)
    ActionText::RichText.find_by(id:, name: 'content', record_type: 'Chapter')
  end

  def requested_chapters
    Chapter.includes(:scanlators).where(id: params[:chapter_ids]).released
  end

  def chapter_content_ids(chapters)
    ActionText::RichText.where(record_type: 'Chapter', name: 'content', record_id: chapters.map(&:id)).ids
  end

  def epub_allowed?(chapters)
    Books::EpubDownloadPermission.allowed?(Array(chapters).compact)
  end

  def set_epub_export_request
    @epub_export_request = EpubExportRequest.find_by!(token: params.expect(:token))
  end

  def authorize_epub_export_owner!
    return if current_user.admin? || @epub_export_request.shared?
    return if current_user.epub_export_requests.exists?(id: @epub_export_request.id)

    handle_forbidden
  end

  def enqueue_epub_export(rich_text_ids, volume_title = nil)
    export_request, cached = find_or_create_epub_export(rich_text_ids, volume_title)
    return render_epub_wait_response unless export_request

    render_epub_enqueue_response(export_request, cached:)
  rescue EpubExportRequest::TooLarge => e
    render_epub_too_large_response(e.message)
  rescue StandardError => _e
    handle_error
  end

  def find_or_create_epub_export(rich_text_ids, volume_title)
    export_request = EpubExportRequest.find_reusable_for(
      user: current_user, rich_text_ids:, volume_title:
    )
    return [export_request, true] if export_request
    return if EpubExportRequest.in_flight_limit_reached?(current_user)

    [create_epub_export(rich_text_ids, volume_title), false]
  end

  def create_epub_export(rich_text_ids, volume_title)
    EpubExportRequest.reject_if_too_large!(rich_text_ids)

    export_request = EpubExportRequest.create!(
      user: current_user, rich_text_ids:, volume_title:
    )
    Books::GenerateEpubJob.perform_later(export_request.id)
    export_request
  end

  def handle_error
    flash[:error] = t('downloads.alerts.error')
    redirect_to request.referer || root_path
  end

  def handle_forbidden
    flash[:alert] = t('downloads.alerts.forbidden')
    redirect_to request.referer || root_path
  end
end
