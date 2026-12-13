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
      :taxonomy, :site_features, :tales,
      keyword_init: true
    ) do
      def total_count
        fictions.size + authors.size + scanlators.size + taxonomy.size + site_features.size + tales.size
      end

      def empty?
        total_count.zero?
      end
    end

    def self.call(query:, fiction_scope:, explicit_tags: false)
      new(query:, fiction_scope:, explicit_tags:).call
    end

    def initialize(query:, fiction_scope:, explicit_tags: false)
      @query = query.to_s.strip
      @fiction_scope = fiction_scope
      @explicit_tags = explicit_tags == true
    end

    def call
      fictions = find_fictions
      Result.new(
        query:, fictions:, chapter_counts: released_chapter_counts(fictions),
        authors: find_authors, scanlators: find_scanlators,
        taxonomy: find_taxonomy, site_features: find_site_features, tales: find_tales
      )
    end

    private

    attr_reader :query, :fiction_scope, :explicit_tags

    def find_fictions
      ids = Fictions::Search.ids(query, limit: 30)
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
      return {} if fictions.empty?

      Chapter.released.where(fiction_id: fictions.map(&:id)).group(:fiction_id).count
    end

    def find_authors
      needle = query.downcase
      cached_authors.select { |author| author.downcase.include?(needle) }.first(AUTHORS_LIMIT)
    end

    def cached_authors
      Rails.cache.fetch('search_overlay_distinct_authors', expires_in: 15.minutes) do
        Fiction.where.not(author: [nil, '']).distinct.order(:author).pluck(:author)
      end
    end

    def find_scanlators
      Scanlator.where('title LIKE ?', like_pattern).order(:title).limit(SCANLATORS_LIMIT).to_a
    end

    def find_taxonomy
      tags = matching_tags.map { |tag| { kind: :tag, record: tag } }
      remaining = TAXONOMY_LIMIT - tags.size
      genres = remaining.positive? ? Genre.where('name LIKE ?', like_pattern).order(:name).limit(remaining).to_a : []
      tags + genres.map { |genre| { kind: :genre, record: genre } }
    end

    def matching_tags
      FictionTags::CatalogFacet.visible(explicit: explicit_tags)
                               .where('name LIKE ?', like_pattern)
                               .order(:name).limit(TAXONOMY_LIMIT).to_a
    end

    def find_site_features
      needle = query.downcase
      SITE_FEATURES.select do |feature|
        feature[:title].downcase.include?(needle) ||
          feature[:keywords].any? { |kw| kw.include?(needle) || needle.include?(kw) }
      end.first(FEATURES_LIMIT)
    end

    def find_tales
      Publication.where('title LIKE ?', like_pattern).order(created_at: :desc).limit(TALES_LIMIT).to_a
    end

    def like_pattern
      @like_pattern ||= "%#{ActiveRecord::Base.sanitize_sql_like(query)}%"
    end
  end
end
