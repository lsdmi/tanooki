# frozen_string_literal: true

module Ui
  # Showcase section header: brand bar, volumetric uppercase heading, gradient rule, and optional right-side action.
  class ShowcaseSectionHeaderComponent < ViewComponent::Base
    renders_one :badge

    def initialize(title:, accent: nil, id: nil, tag: :h2, **options)
      super()
      @title = title
      @accent = accent
      @id = id
      @tag = tag
      assign_options(options)
    end

    def quiet?
      variant == :quiet
    end

    def heading
      [title, accent].compact_blank.join(' ')
    end

    private

    attr_reader :title, :accent, :id, :tag, :margin_class, :variant

    def assign_options(options)
      variant = options.fetch(:variant, :showcase)
      @variant = variant.to_sym
      raise ArgumentError, "unknown variant: #{variant.inspect}" unless %i[showcase quiet].include?(@variant)

      @margin_class = options[:margin_class] || default_margin
    end

    def default_margin
      quiet? ? 'mb-3' : 'mb-6 lg:mb-8'
    end
  end
end
