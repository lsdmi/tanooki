# frozen_string_literal: true

module Fictions
  # Showcase banner stays the original kit file. Lettering uses a stored variant when it can.
  module ShowcaseKitUrlsHelper
    include Attachments::PublicUrlHelper

    LETTERING_TRANSFORMATIONS = { resize_to_limit: [960, 320], format: :webp }.freeze

    def showcase_banner_url(fiction)
      attached_image_url(fiction.banner)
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
      if Attachments::VariantProcessing.processable?(blob)
        return attached_image_url(attachment.variant(transformations))
      end

      attached_image_url(attachment)
    rescue ActiveStorage::Error
      attached_image_url(attachment)
    end
  end
end
