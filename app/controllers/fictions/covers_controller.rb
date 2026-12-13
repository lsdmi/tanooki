# frozen_string_literal: true

module Fictions
  # Extra cover art on a fiction: add one, move it to another volume, remove it, or make it the primary cover.
  # Anyone who may edit the fiction can do this. A licensed fiction that is frozen for the user takes no new art.
  class CoversController < ApplicationController
    include TurboFlashStream

    before_action :authenticate_user!
    before_action :set_fiction
    before_action :authorize_fiction
    before_action :set_cover, only: %i[update destroy promote]

    def create
      result = Fictions::Covers::Create.call(fiction: @fiction, image: cover_params[:image],
                                             volume_number: cover_params[:volume_number],
                                             caption: cover_params[:caption])
      return render_failure(result.error.join(' ')) unless result.ok

      render_list(t('fictions.covers.notices.added'), extra: [reset_form_stream])
    end

    # Only the volume and the caption change here. To replace the image, remove the cover and add it again.
    def update
      unless @cover.update(cover_params.slice(:volume_number, :caption))
        return render_failure(@cover.errors.full_messages.join(' '))
      end

      render_list(t('fictions.covers.notices.updated'), extra: [reset_form_stream])
    end

    def destroy
      Fictions::Covers::Destroy.call(@cover)
      render_list(t('fictions.covers.notices.removed'), extra: [reset_form_stream])
    end

    def promote
      result = Fictions::Covers::Promote.call(@cover)
      return render_failure(t("fictions.covers.errors.#{result.error}")) unless result.ok

      @fiction.reload
      render_list(t('fictions.covers.notices.promoted'), extra: [primary_stream])
    end

    private

    def set_fiction
      @fiction = Fiction.friendly.find(params.expect(:fiction_id))
    end

    def set_cover
      @cover = @fiction.covers.find(params.expect(:id))
    end

    def authorize_fiction
      return redirect_to root_path unless Fictions::Authorization.new(current_user, @fiction).edit?
      return unless @fiction.license_frozen_for?(current_user)

      deny(t('fictions.license.frozen'))
    end

    def deny(message)
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream_alert(message), status: :forbidden }
        format.html { redirect_to fiction_path(@fiction), alert: message }
      end
    end

    def cover_params
      params.fetch(:fiction_cover, {}).permit(:image, :volume_number, :caption)
    end

    def render_list(notice, extra: [])
      @fiction.covers.reset
      render turbo_stream: [
        *turbo_stream_notice(notice),
        turbo_stream.replace('fiction_covers', partial: 'fictions/covers/list', locals: { fiction: @fiction }),
        *extra
      ]
    end

    def reset_form_stream
      turbo_stream.replace('fiction_cover_form', partial: 'fictions/covers/form', locals: { fiction: @fiction })
    end

    def primary_stream
      turbo_stream.update('fiction_primary_cover', partial: 'fictions/covers/primary', locals: { fiction: @fiction })
    end

    # Errors show next to the add form, not in the page-wide alert.
    def render_failure(message)
      render turbo_stream: turbo_stream.update('fiction_cover_errors', message), status: :unprocessable_content
    end
  end
end
