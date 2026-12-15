# frozen_string_literal: true

module Admin
  # Review reader feature ideas: accept, move, finish, or decline with a reason (refunds the credit).
  class FeatureRequestsController < ApplicationController
    FILTERS = %w[submitted accepted in_progress done declined].freeze
    PER_PAGE = 50

    before_action :authenticate_user!, :verify_user_permissions
    before_action :set_feature_request, only: :update

    def index
      @filter = FILTERS.include?(params[:filter]) ? params[:filter] : 'submitted'
      @counts = FILTERS.index_with { |status| FeatureRequest.where(status:).count }
      @pagy, @feature_requests = pagy(scoped, limit: PER_PAGE)
    end

    def update
      result = FeatureRequests::UpdateStatus.call(**update_args)
      flash_key = result.ok ? :notice : :alert
      flash_msg = result.ok ? t('admin.feature_requests.updated') : result.error
      redirect_back_or_to admin_feature_requests_path, flash_key => flash_msg, status: :see_other
    end

    private

    def set_feature_request
      @feature_request = FeatureRequest.find(params.expect(:id))
    end

    def scoped
      FeatureRequest.includes(:user).where(status: @filter).order(created_at: :desc)
    end

    def update_args
      permitted = params.expect(feature_request: %i[status admin_note])
      { feature_request: @feature_request, status: permitted[:status], admin_note: permitted[:admin_note] }
    end
  end
end
