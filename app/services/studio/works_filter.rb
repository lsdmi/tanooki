# frozen_string_literal: true

module Studio
  # Filters and sorts the Studio «Твори» list by title query, completion status, and sort order.
  class WorksFilter
    STATUSES = %w[all active finished reports].freeze
    SORTS = %w[title newest updated].freeze

    attr_reader :query, :status, :sort

    def initialize(scope, params = {})
      @scope = scope
      @query = params[:q].to_s.strip
      @status = STATUSES.include?(params[:status]) ? params[:status] : 'all'
      @sort = SORTS.include?(params[:sort]) ? params[:sort] : 'title'
    end

    def call
      apply_sort(apply_status(apply_query(@scope)))
    end

    def counts
      active = @scope.where(completed_at: nil).count
      finished = @scope.where.not(completed_at: nil).count
      reports = with_open_reports(@scope).count
      { all: active + finished, active:, finished:, reports: }
    end

    def url_params(overrides = {})
      {
        q: query.presence,
        status: (status unless status == 'all'),
        sort: (sort unless sort == 'title')
      }.merge(overrides).compact
    end

    private

    def apply_query(rel)
      return rel if query.blank?

      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(query.downcase)}%"
      rel.where('LOWER(fictions.title) LIKE ?', pattern)
    end

    def apply_status(rel)
      case status
      when 'active' then rel.where(completed_at: nil)
      when 'finished' then rel.where.not(completed_at: nil)
      when 'reports' then with_open_reports(rel)
      else rel
      end
    end

    def with_open_reports(rel)
      rel.where(id: ParagraphReport.open.joins(:chapter).select('chapters.fiction_id'))
    end

    def apply_sort(rel)
      case sort
      when 'newest' then rel.order(created_at: :desc)
      when 'updated' then rel.order(updated_at: :desc)
      else rel.finished_last.order(:title)
      end
    end
  end
end
