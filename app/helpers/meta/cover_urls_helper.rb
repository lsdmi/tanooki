# frozen_string_literal: true

module Meta
  # Resized cover URLs for list, card, and blurred page backgrounds.
  module CoverUrlsHelper
    include Attachments::PublicUrlHelper
    include CoverCardPictureHelper
    include CoverCardDimensionsHelper

    PUBLICATION_HEADER_TRANSFORMATIONS = { resize_to_limit: [1600, 600], format: :webp }.freeze
    BACKGROUND_TRANSFORMATIONS = { resize_to_limit: [1280, 1920], format: :webp }.freeze
    AVATAR_TRANSFORMATIONS = { resize_to_limit: [128, 128], format: :webp }.freeze
    SCANLATOR_AVATAR_TRANSFORMATIONS = { resize_to_limit: [256, 256], format: :webp }.freeze
    VIDEO_THUMB_TRANSFORMATIONS = { resize_to_limit: [640, 360], format: :webp }.freeze

    def cover_card_url(attachment)
      urls = cover_card_variant_urls(attachment)
      urls[:webp] || urls[:fallback]
    end

    def cover_thumbnail_url(attachment)
      variant_image_url(attachment, CoverCardPresets::THUMB_TRANSFORMATIONS)
    end

    def cover_background_url(attachment)
      variant_image_url(attachment, BACKGROUND_TRANSFORMATIONS)
    end

    def avatar_image_url(attachment)
      variant_image_url(attachment, AVATAR_TRANSFORMATIONS)
    end

    def scanlator_avatar_url(attachment)
      return asset_path('scanlator_avatar.webp') unless attachment&.attached?

      variant_image_url(attachment, SCANLATOR_AVATAR_TRANSFORMATIONS) || asset_path('scanlator_avatar.webp')
    end

    def publication_cover_header_url(attachment)
      variant_image_url(attachment, PUBLICATION_HEADER_TRANSFORMATIONS)
    end

    def video_thumbnail_url(thumbnail)
      return thumbnail if thumbnail.is_a?(String)

      variant_image_url(thumbnail, VIDEO_THUMB_TRANSFORMATIONS)
    end

    private

    def cover_card_variant_urls(attachment, preset: :card)
      return {} unless attachment&.attached?
      return { fallback: attached_image_url(attachment) } unless variable_cover?(attachment, preset:)

      cover_card_processed_urls(attachment, preset:)
    rescue ActiveStorage::Error
      { fallback: attached_image_url(attachment) }
    end

    def cover_card_processed_urls(attachment, preset:)
      avif_transform, webp_transform = CoverCardPresets.transformations_for(preset)
      urls = {
        avif: resized_cover_url(attachment, avif_transform),
        webp: resized_cover_url(attachment, webp_transform)
      }
      return { fallback: attached_image_url(attachment) } if urls[:webp].blank?
      return urls unless cover_card_srcset_preset?(preset)

      urls.merge(cover_card_srcset_urls(attachment, preset:))
    end

    def cover_card_srcset_urls(attachment, preset:)
      avif_srcset = cover_card_format_srcset(attachment, format: :avif, preset:)
      webp_srcset = cover_card_format_srcset(attachment, format: :webp, preset:)
      return {} if avif_srcset.blank? || webp_srcset.blank?

      { avif_srcset:, webp_srcset: }
    end

    def cover_card_format_srcset(attachment, format:, preset: :card)
      widths = CoverCardPresets.srcset_widths_for(preset)
      entries = widths.filter_map do |width|
        transform = CoverCardPresets.srcset_transformations_for_width(preset, width, format:)
        url = resized_cover_url(attachment, transform)
        "#{url} #{width}w" if url.present?
      end
      return if entries.size != widths.size

      entries.join(', ')
    end

    def variable_cover?(attachment, preset: :card)
      return false unless attachment&.attached?

      blob = attachment.blob
      return true if Attachments::VariantProcessing.processable?(blob)

      _avif, webp = CoverCardPresets.transformations_for(preset)
      Attachments::StoredVariant.image(blob, webp).present?
    end

    def variant_image_url(attachment, transformations)
      return unless attachment&.attached?

      resized_cover_url(attachment, transformations) || attached_image_url(attachment)
    rescue ActiveStorage::Error
      attached_image_url(attachment)
    end

    def resized_cover_url(attachment, transformations)
      blob = attachment.blob
      if Attachments::VariantProcessing.processable?(blob)
        return attached_image_url(attachment.variant(transformations))
      end

      stored = Attachments::StoredVariant.image(blob, transformations)
      attached_image_url(stored) if stored
    end
  end
end
