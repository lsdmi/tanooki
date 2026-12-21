# frozen_string_literal: true

module Fictions
  # Resized showcase banner and lettering URLs. Falls back to the original when variants cannot be stored.
  module ShowcaseKitUrlsHelper
    BANNER_TRANSFORMATIONS = { resize_to_limit: [2560, 440], format: :webp }.freeze
    LETTERING_TRANSFORMATIONS = { resize_to_limit: [960, 320], format: :webp }.freeze

    def showcase_banner_url(fiction)
      showcase_kit_url(fiction.banner, BANNER_TRANSFORMATIONS)
    end

    def showcase_lettering_url(fiction)
      showcase_kit_url(fiction.lettering, LETTERING_TRANSFORMATIONS)
    end

    def showcase_preload_slide(fiction)
      { banner: showcase_banner_url(fiction), lettering: showcase_lettering_url(fiction) }
    end

    private

    def showcase_kit_url(attachment, transformations)
      blob = attachment.blob
      return url_for(attachment.variant(transformations)) if Attachments::VariantProcessing.processable?(blob)

      url_for(attachment)
    rescue ActiveStorage::Error
      url_for(attachment)
    end
  end
end
