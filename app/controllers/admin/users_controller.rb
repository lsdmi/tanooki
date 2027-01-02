# frozen_string_literal: true

module Admin
  # Shows a member's Baka credits, recent ledger, and whether they hide AI translations.
  class UsersController < ApplicationController
    LEDGER_LIMIT = 40

    before_action :authenticate_user!, :verify_user_permissions

    def show
      @user = User.find(params.expect(:id))
      @ledger_entries = @user.site_credit_ledger_entries.order(created_at: :desc).limit(LEDGER_LIMIT)
    end
  end
end
