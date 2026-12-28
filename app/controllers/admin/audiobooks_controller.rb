# frozen_string_literal: true

module Admin
  # Owner queue: paid fiction requests first, then the next unfinished pilot chapter.
  class AudiobooksController < ApplicationController
    before_action :authenticate_user!, :verify_user_permissions

    def index
      Audiobooks::SettlePending.call
      @trace = Audiobooks::AdminTrace.call
      @request_groups = grouped_requests
      @next_pilot_chapter = Audiobooks::Pilot.next_chapter
    end

    def inbox
      chapter = Chapter.find(params.expect(:chapter_id))
      path = Audiobooks::WriteInbox.call(chapter)
      redirect_to admin_audiobooks_path, notice: "Текст покладено в #{path}", status: :see_other
    rescue ArgumentError => e
      redirect_to admin_audiobooks_path, alert: e.message, status: :see_other
    end

    def decline
      request = AudiobookRequest.pending.find(params.expect(:request_id))
      result = Audiobooks::RefundRequest.call(request:)
      flash_key = result.ok ? :notice : :alert
      flash_msg = result.ok ? t('admin.audiobooks.declined') : result.error
      redirect_to admin_audiobooks_path, flash_key => flash_msg, status: :see_other
    end

    def upload
      chapter = Chapter.find(params.expect(:chapter_id))
      result = Audiobooks::AttachListenedFile.call(
        chapter:, file: upload_params[:file], duration_seconds: upload_params[:duration_seconds]
      )
      flash_key = result.ok ? :notice : :alert
      flash_msg = result.ok ? 'Розділ став ready.' : result.error
      redirect_to admin_audiobooks_path, flash_key => flash_msg, status: :see_other
    end

    def fulfill
      fiction = Fiction.find(params.expect(:fiction_id))
      result = Audiobooks::FulfillFictionRequests.call(fiction:)
      flash_key = result.ok ? :notice : :alert
      flash_msg = result.ok ? t('admin.audiobooks.fulfilled', count: result.count) : result.error
      redirect_to admin_audiobooks_path, flash_key => flash_msg, status: :see_other
    end

    private

    def grouped_requests
      AudiobookRequest.pending_first.includes(:user, :fiction).group_by(&:fiction)
                      .sort_by { |_fiction, requests| [-requests.size, requests.first.created_at] }
    end

    def upload_params
      params.expect(chapter_audio: %i[file duration_seconds])
    end
  end
end
