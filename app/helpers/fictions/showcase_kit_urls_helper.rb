# frozen_string_literal: true

module Fictions
  # Showcase banner stays the original kit file. Lettering uses a stored variant when it can.
  module ShowcaseKitUrlsHelper
    LETTERING_TRANSFORMATIONS = { resize_to_limit: [960, 320], format: :webp }.freeze

    def showcase_banner_url(fiction)
      url_for(fiction.banner)
    end

    def showcase_lettering_url(fiction)
      showcase_kit_url(fiction.lettering, LETTERING_TRANSFORMATIONS)
    end

    def showcase_preload_slide(fiction)
      {
        banner: showcase_banner_url(fiction),
        lettering: showcase_lettering_url(fiction),
        href: fiction_path(fiction),
        title: fiction.title,
        origin: fiction.ukrainian?
      }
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
