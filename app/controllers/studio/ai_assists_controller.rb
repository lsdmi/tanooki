# frozen_string_literal: true

module Studio
  # Team or admin writes the AI-assist state of one fiction+team pair.
  class AiAssistsController < ApplicationController
    before_action :authenticate_user!

    def update
      result = AiTranslationMarkers::Declare.call(
        user: current_user,
        fiction:,
        scanlator:,
        ai_assist: params[:ai_assist]
      )
      respond_to do |format|
        format.turbo_stream { render_stream(result) }
        format.html { redirect_after(result) }
      end
    end

    private

    def fiction
      Fiction.find(params.expect(:fiction_id))
    end

    def scanlator
      Scanlator.find(params.expect(:scanlator_id))
    end

    def redirect_after(result)
      if result.success?
        redirect_back_or_to studio_section_path(section: 'works'),
                            notice: t('ai_translation_markers.saved')
      else
        redirect_back_or_to studio_section_path(section: 'works'),
                            alert: result.error
      end
    end

    def render_stream(result)
      if result.success?
        render turbo_stream: replace_pair_list(saved: true)
      else
        render turbo_stream: [replace_pair_list(error: result.error), *turbo_stream_alert(result.error)],
               status: :unprocessable_content
      end
    end

    def replace_pair_list(saved: false, error: nil)
      turbo_stream.replace(
        helpers.ai_translation_studio_dom_id(fiction),
        partial: 'ai_translation_markers/pair_list',
        locals: pair_list_locals(saved:, error:)
      )
    end

    def pair_list_locals(saved:, error:)
      board = AiTranslationMarkers::StudioBoard.new(user: current_user, fictions: [fiction])
      {
        fiction:,
        rows: board.rows_for(fiction),
        saved:,
        error:,
        open: params[:keep_open].present?
      }
    end
  end
end
