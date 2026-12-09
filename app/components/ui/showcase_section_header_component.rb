# frozen_string_literal: true

module Ui
  # Showcase section header: brand bar, volumetric uppercase heading, gradient rule, and optional right-side action.
  class ShowcaseSectionHeaderComponent < ViewComponent::Base
    renders_one :badge

    def initialize(title:, accent: nil, id: nil, tag: :h2, margin_class: 'mb-6 lg:mb-8')
      super()
      @title = title
      @accent = accent
      @id = id
      @tag = tag
      @margin_class = margin_class
    end

    private

    attr_reader :title, :accent, :id, :tag, :margin_class
  end
end
