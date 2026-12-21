# frozen_string_literal: true

module Ui
  # Horizontal rail with minimal prev/next chevrons. The yielded scroller owns overflow.
  class RailScrollComponent < ViewComponent::Base
    renders_one :rail

    def initialize(label:)
      super()
      @label = label
    end

    private

    attr_reader :label
  end
end
