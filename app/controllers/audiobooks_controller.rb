# frozen_string_literal: true

# Public audio page: promo for everyone, library for subscribers, unlocks for credit holders.
class AudiobooksController < ApplicationController
  def show
    Audiobooks::SettlePending.call
    @library = Audiobooks::Library.grouped
    @ready_count = @library.sum { |_fiction, chapters| chapters.size }
    @entitled_chapters = entitled_chapters
    @pending_requests = pending_requests
    @credits = current_user&.site_credits.to_i
  end

  private

  def library_open?
    Audiobooks::ListenAccess.library?(current_user)
  end

  def entitled_chapters
    return [] if current_user.blank? || library_open?

    includes = { chapter: [:chapter_audio, { fiction: { cover_attachment: :blob } }] }
    current_user.audiobook_entitlements.includes(includes).filter_map do |entitlement|
      chapter = entitlement.chapter
      chapter if chapter && Audiobooks::Delivery.available?(chapter)
    end
  end

  def pending_requests
    return AudiobookRequest.none if current_user.blank?

    current_user.audiobook_requests.pending.includes(:fiction)
  end
end
