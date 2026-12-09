# frozen_string_literal: true

module Root
  # Hero call-to-action pair for the home page. Four directions are kept side by side in Lookbook
  # (`Root::HeroButtonsComponentPreview`) until one is picked and wired into `root/_hero`.
  class HeroButtonsComponent < ViewComponent::Base
    VARIANTS = %i[text_arrow solid_sharp icon_only book_card].freeze

    def initialize(primary_href:, primary_label:, secondary_href:, secondary_label:, **options)
      super()
      @primary_href = primary_href
      @primary_label = primary_label
      @secondary_href = secondary_href
      @secondary_label = secondary_label
      @variant = options.fetch(:variant, :text_arrow).to_sym
      @link_options = options.fetch(:link_options, {})
    end

    def before_render
      raise ArgumentError, "unknown hero buttons variant: #{@variant}" unless VARIANTS.include?(@variant)
    end

    private

    attr_reader :primary_href, :primary_label, :secondary_href, :secondary_label, :variant, :link_options
  end
end
