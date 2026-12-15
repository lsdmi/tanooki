# frozen_string_literal: true

# Readers spend a BuyMeACoffee-backed credit to propose a site idea. Index shows the form when credits remain;
# create spends exactly one credit under the user row lock.
class FeatureRequestsController < ApplicationController
  before_action :authenticate_user!

  def index
    load_index
  end

  def create
    attrs = feature_request_params
    result = FeatureRequests::Create.call(user: current_user, title: attrs[:title], description: attrs[:description])

    if result.ok
      redirect_to feature_requests_path, notice: t('feature_requests.created')
    else
      load_index(FeatureRequest.new(attrs))
      @feature_request.errors.add(:base, result.error)
      render :index, status: :unprocessable_content
    end
  end

  private

  def load_index(feature_request = FeatureRequest.new)
    @credits = current_user.reload.feature_request_credits
    @feature_request = feature_request
    @feature_requests = current_user.feature_requests.order(created_at: :desc)
  end

  def feature_request_params
    params.expect(feature_request: %i[title description])
  end
end
