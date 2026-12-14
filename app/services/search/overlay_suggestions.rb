# frozen_string_literal: true

module Search
  # Builds grouped instant-search suggestions for the navbar overlay.
  # Respects the caller's fiction scope (18+ switch + user content filter) and explicit-tags flag.
  class OverlaySuggestions
    FICTIONS_LIMIT = 6
    AUTHORS_LIMIT = 3
    SCANLATORS_LIMIT = 3
    TAXONOMY_LIMIT = 4
    FEATURES_LIMIT = 2
    TALES_LIMIT = 2

    SITE_FEATURES = [
      { title: 'Покемони', subtitle: 'Дикі зустрічі та покедекс', path: '/pokemon/wild',
        keywords: %w[покемон покемони пікачу pokemon дикий покедекс] },
      { title: 'Добірки', subtitle: 'Колекції та полиці читачів', path: '/bookshelves',
        keywords: %w[добірки полиці топи колекції shelves] },
      { title: 'Календар оновлень', subtitle: 'Розклад виходу розділів', path: '/fictions/calendar',
        keywords: %w[календар розклад оновлення calendar] },
      { title: 'Сховище', subtitle: 'Повний каталог творів із фільтрами', path: '/fictions/alphabetical',
        keywords: %w[сховище читальня каталог ранобе] },
      { title: 'Команди перекладу', subtitle: 'Усі перекладачі сайту', path: '/scanlators',
        keywords: %w[переклади перекладачі команди сканлейтери] }
    ].freeze

    Result = Struct.new(
      :query, :fictions, :chapter_counts, :authors, :scanlators,
      :taxonomy, :site_features, :tales, :hidden_eighteen, keyword_init: true
    ) do
      def total_count = fictions.size + authors.size + scanlators.size + taxonomy.size + site_features.size + tales.size
      def empty? = total_count.zero?
      def hidden_eighteen? = hidden_eighteen == true
    end

    def self.call(query:, fiction_scope:, explicit_tags: false, check_hidden_eighteen: false)
      new(query:, fiction_scope:, explicit_tags:, check_hidden_eighteen:).call
    end

    def initialize(query:, fiction_scope:, explicit_tags: false, check_hidden_eighteen: false)
      @query = query.to_s.strip
      @fiction_scope = fiction_scope
      @explicit_tags = explicit_tags == true
      @check_hidden_eighteen = check_hidden_eighteen == true
    end

    def call
      ids = Fictions::Search.ids(query, limit: 30)
      fictions = find_fictions(ids)
      Result.new(
        query:, fictions:, chapter_counts: released_chapter_counts(fictions),
        authors: find_authors, scanlators: find_scanlators,
        taxonomy: find_taxonomy, site_features: find_site_features, tales: find_tales,
        hidden_eighteen: check_hidden_eighteen && Fictions::Search.hidden_eighteen_matches?(ids, query)
      )
    end

    private

    attr_reader :query, :fiction_scope, :explicit_tags, :check_hidden_eighteen

    def find_fictions(ids)
      scope = if ids.nil?
                Fictions::Search.like_scope(fiction_scope, query).order(:title)
              elsif ids.any?
                FictionListSorter.with_relevance_order(fiction_scope.where(id: ids), ids)
              else
                fiction_scope.none
              end

      scope.includes(:scanlators, cover_attachment: :blob).limit(FICTIONS_LIMIT).to_a
    end

    def released_chapter_counts(fictions)
      fictions.to_h { |fiction| [fiction.id, fiction.chapter_count.to_i] }
    end

    def find_authors
      directory.authors.select { |author| author.downcase.include?(downcased_query) }.first(AUTHORS_LIMIT)
    end

    def find_scanlators
      directory.scanlators.select { |s| s.title.downcase.include?(downcased_query) }.first(SCANLATORS_LIMIT)
    end

    def find_taxonomy
      tags = matching_tags.map { |tag| { kind: :tag, record: tag } }
      remaining = TAXONOMY_LIMIT - tags.size
      genres = remaining.positive? ? matching_genres(remaining) : []
      tags + genres.map { |genre| { kind: :genre, record: genre } }
    end

    def matching_tags
      directory.tags
               .select { |tag| (explicit_tags || !tag.explicit) && tag.name.downcase.include?(downcased_query) }
               .first(TAXONOMY_LIMIT)
    end

    def matching_genres(limit)
      directory.genres.select { |genre| genre.name.downcase.include?(downcased_query) }.first(limit)
    end

    def find_site_features
      SITE_FEATURES.select do |feature|
        feature[:title].downcase.include?(downcased_query) ||
          feature[:keywords].any? { |kw| kw.include?(downcased_query) || downcased_query.include?(kw) }
      end.first(FEATURES_LIMIT)
    end

    def find_tales
      directory.tales.select { |tale| tale.title.downcase.include?(downcased_query) }.first(TALES_LIMIT)
    end

    def directory
      @directory ||= Search::OverlayDirectory.current
    end

    def downcased_query
      @downcased_query ||= query.downcase
    end
  end
end
