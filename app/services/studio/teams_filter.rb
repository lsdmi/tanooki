# frozen_string_literal: true

module Studio
  # Filters and sorts a user's studio teams (scanlators) by title query and sort order.
  class TeamsFilter
    SORTS = %w[title fictions newest].freeze

    attr_reader :query, :sort

    def initialize(scope, params = {})
      @scope = scope
      @query = params[:q].to_s.strip
      @sort = SORTS.include?(params[:sort].to_s) ? params[:sort].to_s : 'title'
    end

    def call
      rel = apply_query(@scope)
      apply_sort(rel)
    end

    def url_params(overrides = {})
      {
        q: query.presence,
        sort: (sort unless sort == 'title')
      }.merge(overrides).compact
    end

    private

    def apply_query(rel)
      return rel if query.blank?

      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(query.downcase)}%"
      rel.where('LOWER(scanlators.title) LIKE :q', q: pattern)
    end

    def apply_sort(rel)
      case sort
      when 'fictions' then rel.reorder(fictions_count: :desc, title: :asc)
      when 'newest' then rel.reorder(created_at: :desc)
      else rel.reorder(title: :asc)
      end
    end
  end
end
