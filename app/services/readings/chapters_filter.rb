# frozen_string_literal: true

module Readings
  # Filters and orders a fiction's studio chapters list by title/number query, status chip, and sort direction.
  class ChaptersFilter
    STATUSES = %w[all draft scheduled reports].freeze
    SORTS = %w[newest oldest].freeze
    OLDEST_ORDER_SQL = Arel.sql(
      "CASE WHEN chapters.status = 'draft' THEN 0 ELSE 1 END, " \
      'COALESCE(volume_number, 0) ASC, number ASC, ' \
      'COALESCE(chapters.published_at, chapters.created_at) ASC'
    )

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
        draft: @scope.where(status: Chapter.statuses[:draft]).count,
        scheduled: scheduled_scope(@scope).count,
        reports: with_open_reports(@scope).count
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
      when 'draft' then rel.where(status: Chapter.statuses[:draft])
      when 'scheduled' then scheduled_scope(rel)
      when 'reports' then with_open_reports(rel)
      else rel
      end
    end

    def scheduled_scope(rel)
      rel.where(status: Chapter.statuses[:published]).where('chapters.published_at > ?', Time.current)
    end

    def with_open_reports(rel)
      rel.where(id: ParagraphReport.open.select(:chapter_id))
    end

    def apply_query(rel)
      return rel if query.blank?

      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(query.downcase)}%"
      rel.where("LOWER(COALESCE(chapters.title, '')) LIKE :q OR CAST(chapters.number AS CHAR) LIKE :q", q: pattern)
    end

    def apply_sort(rel)
      sort == 'oldest' ? rel.reorder(OLDEST_ORDER_SQL) : rel
    end
  end
end
