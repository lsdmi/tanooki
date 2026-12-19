# frozen_string_literal: true

module Fictions
  # Catalog showcase: cover card beside the title, kicker, genres, read link, and fiction page link.
  class ShowcaseSlideOverlayComponent < ViewComponent::Base
    include Layout::TurboDriveHelper
    include ShowcaseSlideOverlayComponentStyles

    LAYOUTS = %i[responsive mobile_minimal].freeze
    BLURB_CHARS = 160
    GENRE_LIMIT = 3

    def initialize(fiction:, links:, **options)
      super()
      @fiction = fiction
      @read_href = links.fetch(:read)
      @fiction_href = links.fetch(:fiction)
      assign_options(options)
      validate!
    end

    private

    attr_reader :fiction, :read_href, :fiction_href, :read_label, :continue_note, :eager_link_preload, :layout,
                :content_rail, :another_path

    def assign_options(options)
      @read_label = options.fetch(:read_label, I18n.t('fictions.showcase.read'))
      @continue_note = options[:continue_note]
      @eager_link_preload = options.fetch(:eager_link_preload, false)
      @layout = options.fetch(:layout, :responsive).to_sym
      @content_rail = options.fetch(:content_rail, true)
      @another_path = options[:another_path]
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

    def title_words
      fiction.title.to_s.split
    end

    def title_lead
      return fiction.title if title_accent.blank?

      title_words[0...-1].join(' ')
    end

    def title_accent
      return if title_words.size < 2
      return if title_length_bucket == :long

      title_words.last
    end

    def title_length_bucket
      length = fiction.title.to_s.squish.length
      return :short if length <= 18
      return :medium if length <= 32

      :long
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

    def showcase_meta_items
      [rating_meta, chapters_meta, status_meta].compact
    end

    def cover_attached?
      fiction.try(:cover)&.attached?
    end

    def rating_meta
      rating_label
    end

    def chapters_meta
      count = fiction.try(:chapter_count)
      return if count.blank?

      helpers.t('fictions.hero.stats.chapters', count: count)
    end

    def status_meta
      fiction.try(:public_listing_label).presence || fiction.try(:listing_state_label).presence
    end

    def showcase_genres
      records = Array(fiction.try(:genres))
      return [] if records.empty?

      slugs = records.to_h { |genre| [genre.name, genre.slug] }
      names = Genre.sort_labels_adult_first(slugs.keys, slugs:).first(GENRE_LIMIT)
      names.filter_map { |name| records.find { |genre| genre.name == name } }
    end
  end
end
