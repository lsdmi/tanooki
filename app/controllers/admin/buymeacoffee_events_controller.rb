# frozen_string_literal: true

module Admin
  # Browse BuyMeACoffee webhook events and bind unmatched payments to a Baka user.
  class BuymeacoffeeEventsController < ApplicationController
    FILTERS = %w[unmatched matched refunded ignored].freeze
    PER_PAGE = 50

    before_action :authenticate_user!, :verify_user_permissions
    before_action :set_event, only: :update

    def index
      @filter = FILTERS.include?(params[:filter]) ? params[:filter] : 'unmatched'
      @counts = FILTERS.index_with { |status| BuymeacoffeeEvent.where(status:).count }
      @pagy, @events = pagy(scoped, limit: PER_PAGE)
    end

    def update
      result = Buymeacoffee::BindEvent.call(event: @event, user: bind_user)
      if result.ok
        redirect_back_or_to admin_buymeacoffee_events_path, notice: t('admin.buymeacoffee_events.bound'),
                                                            status: :see_other
      else
        redirect_back_or_to admin_buymeacoffee_events_path, alert: result.error, status: :see_other
      end
    end

    private

    def set_event
      @event = BuymeacoffeeEvent.find(params.expect(:id))
    end

    def scoped
      BuymeacoffeeEvent.includes(:user).where(status: @filter).order(created_at: :desc)
    end

    def bind_user
      email = params.expect(buymeacoffee_event: [:user_email])[:user_email].to_s.strip.downcase
      User.find_by(email:) if email.present?
    end
  end
end
