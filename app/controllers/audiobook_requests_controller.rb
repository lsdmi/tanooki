# frozen_string_literal: true

# Signed-in readers without a subscription spend one credit to request a fiction voice-over.
class AudiobookRequestsController < ApplicationController
  before_action :authenticate_user!

  def create
    if Audiobooks::ListenAccess.library?(current_user)
      return redirect_back_or_to audio_path, notice: t('audiobooks.already_open'), status: :see_other
    end

    fiction = Fiction.friendly.find(params.expect(:fiction_id))
    result = Audiobooks::RequestFiction.call(user: current_user, fiction:)
    redirect_back_or_to audio_path, **request_flash(result), status: :see_other
  end

  private

  def request_flash(result)
    return { alert: result.error } unless result.ok

    { notice: t('audiobooks.requested') }
  end
end
