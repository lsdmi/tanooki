# frozen_string_literal: true

module Meta
  # Resolves <meta name="description"> copy from page assigns, routes, and I18n.
  class PageDescription
    include Rails.application.routes.url_helpers

    DEFAULT_DESCRIPTION = 'Читати ранобе, веб-новели та фанфіки українською онлайн на Баці. ' \
                          'Сотні історій і щоденні оновлення; також новини аніме та манґи.'
    MAX_GENRE_DESCRIPTION_LENGTH = 160
    STATIC_DESCRIPTION_PATHS = %i[
      fictions_path
      bookshelves_path
      youtube_videos_path
      alphabetical_fictions_path
      calendar_fictions_path
      tales_path
      rules_path
      friends_path
      privacy_path
      translation_requests_path
    ].freeze
    SENTENCE_BOUNDARY = /(?<=[.?!])\s+/

    def self.static_path?(request_path)
      helpers = Rails.application.routes.url_helpers
      STATIC_DESCRIPTION_PATHS.any? { |path_helper| request_path == helpers.public_send(path_helper) }
    end

    def initialize(**context)
      @context = context
    end

    def resolve
      description_from_record || description_from_genre || description_from_scanlator ||
        description_from_static_path || description_from_annual_awards || DEFAULT_DESCRIPTION
    end

    private

    attr_reader :context

    def description_from_record = (object_description if description_object.present?)
    def description_from_genre = (genre_meta_description if context[:genre_show_page])
    def description_from_scanlator = (scanlator_description if scanlator&.persisted?)

    def description_from_annual_awards
      year = context[:annual_awards_year]
      I18n.t('meta.description.annual_awards.show', year:) if year
    end

    def description_from_static_path
      return unless self.class.static_path?(context.fetch(:request_path))

      key = "meta.description.#{context[:controller_name]}.#{context[:action_name]}"
      I18n.t(key) if I18n.exists?(key)
    end

    def description_object
      [publication, fiction, chapter&.fiction, youtube_video, bookshelf, contest].compact.find(&:persisted?)
    end

    def object_description
      %i[publication fiction chapter bookshelf contest].each do |kind|
        record = context[kind]
        next unless record&.persisted?

        return send(:"#{kind}_description")
      end
      youtube_video&.description
    end

    def chapter_description
      return chapter_scanlator_description if chapter.scanlators.any?

      "Читати #{chapter.display_title} \"#{chapter.fiction_title}\" за авторства #{chapter.author}."
    end

    def chapter_scanlator_description
      "Читати #{chapter.display_title} \"#{chapter.fiction_title}\" у перекладі команди " \
        "\"#{chapter.scanlators.map(&:title).to_sentence}\"."
    end

    def fiction_description = FictionSeo.new(fiction).meta_description
    def contest_description = ContestSeo.new(contest).meta_description
    def publication_description = first_sentence(publication.description.to_plain_text)

    def bookshelf_description
      fiction_titles = bookshelf.fictions.limit(3).pluck(:title).to_sentence
      "#{bookshelf.title} від #{bookshelf.user_name}. #{bookshelf.description}." \
        "Зокрема #{fiction_titles}#{' та інші твори' if bookshelf.fictions.count > 3}."
    end

    def scanlator_description
      titles = scanlator.fictions.limit(5).pluck(:title).to_sentence.truncate(75)
      "#{scanlator.title} перекладають ранобе та фанфіки українською " \
        "(#{titles}). " \
        'Читайте онлайн на Бака!'
    end

    def genre_meta_description
      blurb = genre.description.to_s.strip.presence
      return I18n.t('meta.description.genres.show', name: genre.name, count: genre.fictions.count) if blurb.blank?

      tail = ' Читати українською на Баці.'
      "#{blurb.truncate(MAX_GENRE_DESCRIPTION_LENGTH - tail.length, separator: /\s/, omission: '…')}#{tail}"
    end

    def first_sentence(text) = text.to_s.split(SENTENCE_BOUNDARY).first.presence || text.to_s

    def publication = context[:publication]
    def fiction = context[:fiction]
    def chapter = context[:chapter]
    def youtube_video = context[:youtube_video]
    def bookshelf = context[:bookshelf]
    def scanlator = context[:scanlator]
    def genre = context[:genre]
    def contest = context[:contest]
  end
end
