# frozen_string_literal: true

module Admin
  # Owner screen for the current showcase season kits.
  class ShowcasesController < ApplicationController
    before_action :authenticate_user!, :verify_user_permissions

    def show
      @form = Fictions::ShowcaseKitForm.new
    end

    def update
      @form = Fictions::ShowcaseKitForm.new(**form_attributes)
      if @form.save
        redirect_to admin_showcase_path, notice: t('admin.showcase.updated'), status: :see_other
      else
        render :show, status: :unprocessable_content
      end
    end

    private

    def form_attributes
      permitted = params.expect(showcase: [:name, { slots: [%i[slug banner lettering]] }])
      slots = Array(permitted[:slots]).first(ShowcaseSeason::SLOT_COUNT).map.with_index(1) do |slot, position|
        Fictions::ShowcaseKitForm::Slot.new(
          position:,
          slug: slot[:slug],
          banner: slot[:banner],
          lettering: slot[:lettering]
        )
      end
      { name: permitted[:name], slots: }
    end
  end
end
