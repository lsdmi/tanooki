# frozen_string_literal: true

module Library
  # Item of the ⋮ menu of a /library row: stops («Не слідкувати за цим твором») or resumes («Слідкувати знову»)
  # new-chapter notifications for one fiction. It posts through Turbo and is replaced in place by
  # NotificationMutesController, so its DOM id is derived from the fiction: one toggle per fiction on a page.
  class FollowToggleComponent < ViewComponent::Base
    include Ui::StrokeIconHelper

    def initialize(fiction:, mute:)
      super()
      @fiction = fiction
      @mute = mute
    end

    def dom_id
      "library-follow-#{fiction.id}"
    end

    private

    attr_reader :fiction, :mute

    def following?
      mute.nil?
    end

    def form_options
      return { url: notification_mutes_path, method: :post, class: 'contents' } if following?

      { url: notification_mute_path(mute), method: :delete, class: 'contents' }
    end

    def label
      t(following? ? 'notifications.mute.mute' : 'notifications.mute.unmute')
    end

    def icon
      following? ? :bell : :bell_off
    end
  end
end
