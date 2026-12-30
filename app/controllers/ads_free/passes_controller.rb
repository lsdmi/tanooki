# frozen_string_literal: true

module AdsFree
  # Signed-in readers spend one credit to hide AdSense for twelve months.
  class PassesController < ApplicationController
    before_action :authenticate_user!

    def create
      result = Purchase.call(user: current_user)
      redirect_to studio_section_path(section: 'shop'), **pass_flash(result), status: :see_other
    end

    private

    def pass_flash(result)
      return { alert: result.error } unless result.ok

      { notice: t('studio.shop.items.ads_free.purchased') }
    end
  end
end
