# frozen_string_literal: true

module ParagraphReports
  # Open paragraph error reports for Studio: team chapters for members, all open for admins.
  # Studio cards are grouped by chapter + block_index + digest so duplicate reader signals share one row.
  class InboxCollector
    def initialize(user)
      @user = user
    end

    def call
      relation.preload(:user, { chapter: :fiction })
              .order(created_at: :desc)
    end

    def groups
      call.to_a
          .group_by { |report| [report.chapter_id, report.block_index, report.digest] }
          .values
          .map { |reports| InboxGroup.from_reports(reports) }
          .sort_by { |group| -group.created_at.to_i }
    end

    def open_count
      relation.count
    end

    # Number of open report groups in this inbox, counted in SQL so callers need not load the reports.
    def group_count
      relation.group(:chapter_id, :block_index, :digest).count.size
    end

    # Newest open report id in this user's inbox (for nav «seen» cursor).
    def latest_open_id
      relation.maximum(:id)
    end

    private

    attr_reader :user

    def relation
      scope = ParagraphReport.open
      return scope if user.admin?

      scope.for_scanlator_ids(user.scanlators.select(:id))
    end
  end
end
