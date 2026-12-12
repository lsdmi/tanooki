# frozen_string_literal: true

module Studio
  # Filters and sorts a user's studio publications by title query, status chip, and sort order.
  class PostsFilter
    STATUSES = %w[all published draft].freeze
    SORTS = %w[newest popular title].freeze

    attr_reader :query, :status, :sort

    def initialize(scope, params = {})
      @scope = scope
      @query = params[:q].to_s.strip
      @status = STATUSES.include?(params[:status].to_s) ? params[:status].to_s : 'all'
      @sort = SORTS.include?(params[:sort].to_s) ? params[:sort].to_s : 'newest'
    end

    def call
      rel = apply_status(@scope)
      rel = apply_query(rel)
      apply_sort(rel)
    end

    def counts
      {
        all: @scope.count,
        published: @scope.published.count,
        draft: @scope.drafts.count
      }
    end

    def url_params(overrides = {})
      {
        q: query.presence,
        status: (status unless status == 'all'),
        sort: (sort unless sort == 'newest')
      }.merge(overrides).compact
    end

    private

    def apply_status(rel)
      case status
      when 'published' then rel.published
      when 'draft' then rel.drafts
      else rel
      end
    end

    def apply_query(rel)
      return rel if query.blank?

      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(query.downcase)}%"
      rel.where('LOWER(publications.title) LIKE :q', q: pattern)
    end

    def apply_sort(rel)
      case sort
      when 'popular' then rel.reorder(views: :desc, created_at: :desc)
      when 'title' then rel.reorder(title: :asc, created_at: :desc)
      else rel.reorder(created_at: :desc)
      end
    end
  end
end
