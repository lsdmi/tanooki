# frozen_string_literal: true

module Fictions
  # Portrait cover in the fiction hero. Renders a single cover frame when there are no visible extra covers,
  # and a swipeable / keyboard-navigable gallery with dots and a fullscreen lightbox when extra covers exist.
  class CoverGalleryComponent < ViewComponent::Base
    include Meta::CoverUrlsHelper
    include HeroBandComponentStyles

    Slide = Data.define(:attachment, :alt, :meta)

    def initialize(fiction:)
      super()
      @fiction = fiction
    end

    private

    attr_reader :fiction

    def slides
      @slides ||= build_slides
    end

    def gallery?
      slides.size > 1
    end

    def build_slides
      list = []
      list << Slide.new(attachment: fiction.cover, alt: fiction.title.to_s, meta: nil) if fiction.cover.attached?
      list.concat(visible_extra_covers.map { |cover| extra_slide(cover) })
    end

    def extra_slide(cover)
      Slide.new(attachment: cover.image, alt: slide_alt(cover), meta: slide_meta(cover))
    end

    def visible_extra_covers
      attached = fiction.covers.select { |cover| cover.image.attached? }
      return [] if attached.empty?

      active_volumes = active_volume_numbers(attached)
      attached.select { |cover| cover.volume_number.nil? || active_volumes.include?(cover.volume_number) }
    end

    def active_volume_numbers(covers)
      return [] unless covers.any? { |cover| cover.volume_number.present? }

      FictionCover.chapter_volume_numbers(fiction)
    end

    def slide_alt(cover)
      return "#{fiction.title} — #{cover.caption}" if cover.caption.present?
      return "#{fiction.title} — #{volume_label(cover)}" if cover.volume_number.present?

      fiction.title.to_s
    end

    def slide_meta(cover)
      [volume_label(cover), cover.caption.presence].compact.join(' · ').presence
    end

    def volume_label(cover)
      return if cover.volume_number.blank?

      t('fictions.covers.list.volume', number: cover.formatted_volume_number)
    end

    def full_src(attachment)
      attached_image_url(attachment)
    end

    # Hero face of the fiction page: serve the stored cover as-is (no card 400×600 variant).
    def slide_tag(slide, index)
      helpers.image_tag(full_src(slide.attachment), **slide_image_options(slide, index))
    end

    def slide_image_options(slide, index)
      opts = { class: COVER_IMAGE, decoding: 'async', alt: slide.alt }
      apply_slide_dimensions(opts, slide.attachment)
      apply_slide_priority(opts, index)
      opts
    end

    def apply_slide_dimensions(opts, attachment)
      dims = Attachments::ImageDimensions.from_blob(attachment.blob)
      return unless dims

      opts[:width], opts[:height] = dims
    end

    def apply_slide_priority(opts, index)
      if index.zero?
        opts[:loading] = 'eager'
        opts[:fetchpriority] = 'high'
      else
        opts[:loading] = 'lazy'
      end
    end

    def thumb_tag(slide)
      cover_card_picture_tag(slide.attachment, class: 'h-12 w-9 object-cover', width: 72, height: 96,
                                               loading: 'lazy', decoding: 'async', alt: '')
    end
  end
end
