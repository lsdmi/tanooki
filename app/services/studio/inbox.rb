# frozen_string_literal: true

module Studio
  # Studio «Вхідні»: comments (including fiction reviews) and open paragraph-error groups in one newest-first list.
  # The caller passes both sources already loaded in memory. This class merges, filters, and counts them,
  # so pagination works on the combined list and only the visible page needs extra queries.
  class Inbox
    FILTERS = %w[all comments reviews reports].freeze
    PAGE_SIZE = 10

    # kind is :comment or :report. record is a Comment or a ParagraphReports::InboxGroup.
    Entry = Data.define(:kind, :created_at, :record) do
      def comment? = kind == :comment
      def report? = kind == :report
    end

    # Readers without paragraph-report access never see the «Помилки» filter, so it falls back to «Усі».
    def self.normalize_filter(value, reports_allowed:)
      filter = FILTERS.include?(value) ? value : 'all'
      filter == 'reports' && !reports_allowed ? 'all' : filter
    end

    # report_groups load only when the filter shows them; report_count is the cheap group total for the chips.
    def initialize(comments:, report_groups:, report_count:, reports_allowed:, review_comment_ids: Set.new)
      @comments = Array(comments)
      @report_groups = Array(report_groups)
      @report_count = report_count
      @reports_allowed = reports_allowed
      @review_comment_ids = review_comment_ids
    end

    # Counts for each filter chip. The «Помилки» key is absent when the user has no report access.
    def counts
      base = { all: comments.size + report_count, comments: comments.size, reviews: review_comments.size }
      reports_allowed ? base.merge(reports: report_count) : base
    end

    def entries(filter)
      list = case filter
             when 'comments' then comment_entries(comments)
             when 'reviews' then comment_entries(review_comments)
             when 'reports' then report_entries
             else comment_entries(comments) + report_entries
             end
      list.sort_by(&:created_at).reverse
    end

    private

    attr_reader :comments, :report_groups, :report_count, :reports_allowed, :review_comment_ids

    def review_comments
      @review_comments ||= if review_comment_ids.empty?
                             []
                           else
                             comments.select { |comment| review_comment_ids.include?(comment.id) }
                           end
    end

    def comment_entries(records)
      records.map { |comment| Entry.new(kind: :comment, created_at: comment.created_at, record: comment) }
    end

    def report_entries
      report_groups.map { |group| Entry.new(kind: :report, created_at: group.created_at, record: group) }
    end
  end
end
