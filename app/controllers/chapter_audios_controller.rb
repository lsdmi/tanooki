# frozen_string_literal: true

# Serves a ready chapter MP3 to a subscriber, admin, or entitlement holder.
# Range is handled here so the browser can seek. ActionController::Live is not used: Devise throws :warden.
class ChapterAudiosController < ApplicationController
  before_action :authenticate_user!

  def show
    chapter = Chapter.friendly.find(params.expect(:id))
    case Audiobooks::ListenAccess.status(user: current_user, chapter:, age_gate_passed: age_gate_passed?)
    when :not_found then head :not_found
    when :forbidden then head :forbidden
    else serve(chapter.chapter_audio.file.blob)
    end
  end

  private

  def age_gate_passed?
    current_user.adult_content_acknowledged? || session[:adult_content_ack].present?
  end

  def serve(blob)
    response.headers['Cache-Control'] = 'private, no-store'
    response.headers['Accept-Ranges'] = 'bytes'
    blob.open { |file| send_opened_blob(file, blob) }
  end

  def send_opened_blob(file, blob)
    range = requested_range(blob.byte_size)
    return head :range_not_satisfiable if range == :invalid
    return send_range(file, blob, range) if range

    file.rewind
    send_data file.read, type: audio_type(blob), disposition: 'inline', filename: blob.filename.to_s
  end

  def send_range(file, blob, range)
    file.seek(range.begin)
    response.headers['Content-Range'] = "bytes #{range.begin}-#{range.end}/#{blob.byte_size}"
    send_data(
      file.read(range.size),
      status: :partial_content,
      type: audio_type(blob),
      disposition: 'inline',
      filename: blob.filename.to_s
    )
  end

  def requested_range(size)
    header = request.headers['Range']
    return if header.blank?

    ranges = Rack::Utils.get_byte_ranges(header, size)
    return :invalid if ranges.blank? || ranges.size != 1

    ranges.first
  end

  def audio_type(blob)
    blob.content_type_for_serving.presence || 'audio/mpeg'
  end
end
