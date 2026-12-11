# frozen_string_literal: true

module Root
  # Card assembly for the home page «Новини та відео» mixed media feed.
  module TalesHelper
    MIXED_FEED_LIMIT = 9

    COVER_IMAGE_CLASS =
      'h-full w-full object-cover object-center transition-transform duration-300 group-hover/cover:scale-[1.03]'

    def home_mixed_media_feed(top_tale, tales, videos, limit: MIXED_FEED_LIMIT)
      items = mixed_media_items([top_tale, *Array(tales)], :tale) + mixed_media_items(Array(videos), :video)
      items.sort_by { |item| -item[:timestamp].to_i }.first(limit)
    end

    def home_tales_cover_picture(publication, preset:)
      cover_card_picture_tag(
        publication.cover,
        preset: preset,
        alt: publication.title,
        picture_html: { class: 'block h-full w-full' },
        class: COVER_IMAGE_CLASS,
        loading: 'lazy'
      )
    end

    def tale_published_date(publication)
      l(publication.public_at, format: :short).downcase
    end

    private

    def mixed_media_items(records, kind)
      records.compact.uniq(&:id).map do |record|
        { kind:, record:, timestamp: record.published_at || record.created_at }
      end
    end
  end
end
