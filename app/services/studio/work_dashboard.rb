# frozen_string_literal: true

module Studio
  # Read-only signals for one fiction: funnel completions, views, fresh comments, open reports.
  class WorkDashboard
    DROP_LIMIT = 5
    FUNNEL_SOURCES = (ReadingChapterRead::EVENT_SOURCES + %w[device]).freeze

    ChapterRow = Data.define(:chapter, :readers, :views, :drop_ratio, :open_reports)
    DropRow = Data.define(:chapter, :previous_chapter, :readers, :previous_readers, :drop_ratio)
    ReportRow = Data.define(:chapter, :count)
    CommentRow = Data.define(:comment, :label)

    attr_reader :fiction, :user

    def initialize(fiction:, user:)
      @fiction = fiction
      @user = user
    end

    def chapters
      @chapters ||= Library::ChapterCatalog.ordered_chapters(fiction, viewer: user).to_a
    end

    def reading_statuses
      @reading_statuses ||= Fictions::ReadingStatusCounts.new(fiction:).call
    end

    def open_reports_total
      report_counts_by_chapter.values.sum
    end

    def chapter_rows
      @chapter_rows ||= build_chapter_rows
    end

    def report_rows
      @report_rows ||= report_counts_by_chapter
                       .sort_by { |_, count| -count }
                       .filter_map do |chapter_id, count|
                         chapter = chapters_by_id[chapter_id]
                         next unless chapter

                         ReportRow.new(chapter:, count:)
                       end
    end

    def recent_comments
      @recent_comments ||= Comments.new(fiction:, user:, chapter_ids: chapters.map(&:id)).rows
    end

    def sparse_funnel?
      chapter_rows.none? { |row| row.readers.positive? }
    end

    # Biggest reader drop-offs between neighbouring chapters (for the compact readings strip).
    def notable_drops
      drops = chapter_rows.each_cons(2).filter_map { |previous, current| drop_row(previous, current) }
      drops.sort_by { |row| -row.drop_ratio }.first(DROP_LIMIT)
    end

    def shelf_statuses
      Fictions::ReadingStatusCounts::STATUS_ORDER.zip(reading_statuses)
                                                 .reject { |_, count| count.to_i.zero? }
    end

    private

    def drop_row(previous, current)
      return unless current.drop_ratio&.positive?

      DropRow.new(
        chapter: current.chapter,
        previous_chapter: previous.chapter,
        readers: current.readers,
        previous_readers: previous.readers,
        drop_ratio: current.drop_ratio
      )
    end

    def build_chapter_rows
      previous_readers = nil
      chapters.map do |chapter|
        readers = reader_counts.fetch(chapter.id, 0)
        row = chapter_row(chapter, readers, previous_readers)
        previous_readers = readers
        row
      end
    end

    def chapter_row(chapter, readers, previous_readers)
      ChapterRow.new(
        chapter:,
        readers:,
        views: chapter.views.to_i,
        drop_ratio: drop_ratio_for(previous_readers, readers),
        open_reports: report_counts_by_chapter.fetch(chapter.id, 0)
      )
    end

    def drop_ratio_for(previous_readers, readers)
      return nil if previous_readers.nil? || previous_readers.zero?
      return 0.0 if readers >= previous_readers

      ((previous_readers - readers).to_f / previous_readers).round(3)
    end

    def reader_counts
      @reader_counts ||= ReadingChapterRead
                         .where(fiction_id: fiction.id, source: FUNNEL_SOURCES, chapter_id: chapters.map(&:id))
                         .group(:chapter_id)
                         .count('DISTINCT user_id')
    end

    def report_counts_by_chapter
      @report_counts_by_chapter ||= ParagraphReport.open
                                                   .joins(:chapter)
                                                   .where(chapters: { fiction_id: fiction.id })
                                                   .group('chapters.id')
                                                   .count
    end

    def chapters_by_id
      @chapters_by_id ||= chapters.index_by(&:id)
    end
  end
end
