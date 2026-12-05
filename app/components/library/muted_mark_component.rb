# frozen_string_literal: true

module Library
  # «Без сповіщень» next to the meta line of a /library row: the reader stopped new-chapter notifications for this
  # fiction. The wrapper stays when nothing is muted, so NotificationMutesController can swap it from the ⋮ menu
  # without a reload (Turbo ignores the swap on pages that have no row, such as the fiction page).
  class MutedMarkComponent < ViewComponent::Base
    include Ui::StrokeIconHelper

    MARK = 'ml-2 inline-flex items-center gap-1 whitespace-nowrap align-middle text-fg-muted'

    def initialize(fiction:, muted:)
      super()
      @fiction = fiction
      @muted = muted
    end

    def dom_id
      "library-muted-#{fiction.id}"
    end

    private

    attr_reader :fiction, :muted
  end
end
