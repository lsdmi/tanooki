# frozen_string_literal: true

module Root
  # Card assembly for the home page «Новини та відео» mixed media feed.
  module TalesHelper
    MIXED_FEED_LIMIT = 12

    COVER_IMAGE_CLASS = 'h-full w-full object-cover object-center'

    # Phone shows one landscape card and a peek; sm two, md three. From lg the feed is a four-column grid.
    MEDIA_RAIL_SCROLLER_CLASS = [
      '-mr-4 flex list-none snap-x snap-mandatory gap-3.5 overflow-x-auto overscroll-x-contain pb-1',
      '[&>:last-child]:me-4 [-webkit-overflow-scrolling:touch]',
      'sm:-mr-6 sm:gap-7 sm:[&>:last-child]:me-6',
      'lg:mr-0 lg:grid lg:snap-none lg:grid-cols-4 lg:gap-x-7 lg:gap-y-4 lg:overflow-visible lg:pb-0',
      'lg:[&>:last-child]:me-0'
    ].join(' ').freeze

    MEDIA_RAIL_ITEM_CLASS = [
      'w-[calc((100%-0.875rem)/1.35)] shrink-0 snap-start',
      'sm:w-[calc((100%-1.75rem)/2.25)]',
      'md:w-[calc((100%-3.5rem)/3.2)]',
      'lg:w-auto lg:min-w-0'
    ].join(' ').freeze

    def home_mixed_media_feed(top_tale, tales, videos, limit: MIXED_FEED_LIMIT)
      items = mixed_media_items([top_tale, *Array(tales)], :tale) + mixed_media_items(Array(videos), :video)
      items.sort_by { |item| -item[:timestamp].to_i }.first(limit)
    end

    def home_media_rail_scroller_class(*extra)
      [MEDIA_RAIL_SCROLLER_CLASS, *extra].compact_blank.join(' ')
    end

    def home_media_rail_item_class(*extra)
      [MEDIA_RAIL_ITEM_CLASS, *extra].compact_blank.join(' ')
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

    private

    def mixed_media_items(records, kind)
      records.compact.uniq(&:id).map do |record|
        { kind:, record:, timestamp: record.published_at || record.created_at }
      end
    end
  end
end
