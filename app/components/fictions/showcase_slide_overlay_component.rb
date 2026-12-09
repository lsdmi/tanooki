# frozen_string_literal: true

module Fictions
  # Mikai-style showcase overlay: centered title, blurb, rating/views/author, read link.
  class ShowcaseSlideOverlayComponent < ViewComponent::Base
    include Fictions::FormattingHelper
    include Layout::TurboDriveHelper
    include ShowcaseSlideOverlayComponentStyles

    LAYOUTS = %i[responsive mobile_minimal full].freeze
    BLURB_CHARS = 220

    def initialize(fiction:, links:, **options)
      super()
      @fiction = fiction
      @read_href = links.fetch(:read)
      @fiction_href = links.fetch(:fiction)
      @eager_link_preload = options.fetch(:eager_link_preload, false)
      @layout = options.fetch(:layout, :responsive).to_sym
      @content_rail = options.fetch(:content_rail, true)
      @slide_index = options[:slide_index]
      @slide_count = options[:slide_count]
      validate!
    end

    private

    attr_reader :fiction, :read_href, :fiction_href, :eager_link_preload, :layout, :content_rail,
                :slide_index, :slide_count

    def slide_counter_label
      return unless slide_index && slide_count && slide_count > 1

      format('%<current>02d / %<total>02d', current: slide_index + 1, total: slide_count)
    end

    def validate!
      raise ArgumentError, "unknown layout: #{layout}" unless LAYOUTS.include?(layout)
    end

    def rail?
      content_rail
    end

    def mobile_minimal?
      layout == :mobile_minimal
    end

    def showcase_blurb
      raw = fiction.try(:short_description).presence || fiction.try(:description).presence
      return if raw.blank?

      text = raw.to_s.squish
      return text if text.length <= BLURB_CHARS

      "#{text[0, BLURB_CHARS].rstrip}…"
    end

    def rating_label
      fiction.average_rating.positive? ? helpers.number_with_precision(fiction.average_rating, precision: 1) : '—'
    end

    def title_parts
      words = fiction.title.to_s.squish.split
      return [nil, fiction.title.to_s] if words.size <= 1

      [words[0..-2].join(' '), words.last]
    end
  end
end
