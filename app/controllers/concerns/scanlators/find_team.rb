# frozen_string_literal: true

module Scanlators
  # Loads a live team, or 301s an old merged slug to the team that survived.
  module FindTeam
    extend ActiveSupport::Concern

    private

    def set_scanlator
      @scanlator = Scanlator.find(params.expect(:id))
    rescue ActiveRecord::RecordNotFound
      redirect_merged_scanlator || raise
    end

    def redirect_merged_scanlator
      target = Scanlators::MergedRedirect.new(params[:id]).target
      return if target.nil?

      redirect_to merged_scanlator_location(target), status: :moved_permanently
    end

    def merged_scanlator_location(target)
      route = request.path_parameters.merge(id: target.slug)
      url_for(route.merge(request.query_parameters).merge(only_path: true))
    end
  end
end
