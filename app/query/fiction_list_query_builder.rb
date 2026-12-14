# frozen_string_literal: true

# Builds filtered fiction list scopes from index/list params (genre, filters, ordering).
class FictionListQueryBuilder
  TOP_RATED_MIN_AVERAGE = 4.5
  DEFAULT_SORT = 'updated_desc'
  RELEVANCE_SORT = 'relevance'
  SORTS = %w[updated_desc updated_asc title_asc title_desc popular_desc popular_asc rating_desc rating_asc].freeze

  FILTER_STEPS = %i[
    by_genre by_tags by_author only_new_fictions longreads_only
    evening_only top_rated_only finished_only licensed_only matching_query
  ].freeze

  # Third argument is positional on purpose: `params` is a plain filter hash, so keyword args would collide with it.
  # Pass true only when the reader has 18+ on; otherwise 18+ tags neither filter nor match.
  def initialize(relation = Fiction.all, params = {}, explicit_tags = nil)
    @relation = relation
    @params = params.to_h.with_indifferent_access
    @explicit_tags = explicit_tags == true
    @search_matched_ids = nil
  end

  DEFAULT_INCLUDES = [{ cover_attachment: :blob }, :genres, :fiction_ratings].freeze

  attr_reader :search_matched_ids

  def call(includes: DEFAULT_INCLUDES)
    scope = FILTER_STEPS.reduce(@relation) { |results, step| send(step, results) }
    apply_sort(scope).includes(*includes)
  end

  def self.normalize_sort(value, has_query: false)
    key = value.to_s
    return RELEVANCE_SORT if has_query && (key.blank? || key == RELEVANCE_SORT)

    SORTS.include?(key) ? key : DEFAULT_SORT
  end

  def self.title_sort_sql(column = 'fictions.title')
    FictionListSorter.title_sort_sql(column)
  end

  private

  def by_genre(scope)
    return scope if @params['genre'].blank?

    # Filter via subquery so includes(:genres) still loads every genre, not only the matched one.
    scope.where(id: FictionGenre.where(genre_id: @params['genre']).select(:fiction_id))
  end

  def by_tags(scope)
    FictionTags::CatalogFilter.apply(scope, @params['tags'], explicit: @explicit_tags)
  end

  def by_author(scope)
    author = @params['author'].to_s.strip
    return scope if author.blank?

    scope.where(author: author)
  end

  def only_new_fictions(scope)
    return scope if @params['only_new'].blank?

    scope.where(fictions: { created_at: 30.days.ago.. })
  end

  def longreads_only(scope)
    return scope if @params['longreads'].blank?

    # Use a subquery to find fictions with many chapters
    long_fiction_ids = Fiction.joins(:chapters)
                              .merge(Chapter.released)
                              .group('fictions.id')
                              .having('COUNT(chapters.id) >= ?', 100)
                              .pluck(:id)

    scope.where(id: long_fiction_ids)
  end

  def evening_only(scope)
    return scope if @params['evening'].blank?

    # At most 10 released chapters (includes fictions with none: they are not in the "many" set).
    many_chapter_ids = Fiction.joins(:chapters)
                              .merge(Chapter.released)
                              .group('fictions.id')
                              .having('COUNT(chapters.id) > ?', 10)
                              .pluck(:id)

    many_chapter_ids.any? ? scope.where.not(id: many_chapter_ids) : scope
  end

  def top_rated_only(scope)
    return scope if @params['top_rated'].blank?

    top_ids = Fiction.joins(:fiction_ratings)
                     .group('fictions.id')
                     .having('AVG(fiction_ratings.rating) > ?', TOP_RATED_MIN_AVERAGE)
                     .pluck(:id)

    top_ids.any? ? scope.where(id: top_ids) : scope.none
  end

  def finished_only(scope)
    return scope if @params['finished'].blank?

    scope.finished
  end

  def matching_query(scope)
    query = @params['q'].to_s.strip
    return scope if query.length < Fictions::Search::MIN_QUERY_LENGTH

    ids = Fictions::Search.ids(query)
    unless ids.nil?
      @search_matched_ids = ids
      return ids.any? ? scope.where(id: ids) : scope.none
    end

    Fictions::Search.like_scope(scope, query)
  end

  def apply_sort(scope)
    has_query = @params['q'].to_s.strip.length >= Fictions::Search::MIN_QUERY_LENGTH
    sort_key = self.class.normalize_sort(@params['sort'], has_query: has_query)
    if sort_key == RELEVANCE_SORT && @search_matched_ids.present?
      return FictionListSorter.with_relevance_order(scope, @search_matched_ids)
    end

    FictionListSorter.apply(scope, sort_key)
  end

  def licensed_only(scope)
    return scope if @params['licensed'].blank?

    scope.licensed
  end
end
