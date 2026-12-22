# frozen_string_literal: true

module Studio
  class WorkDashboard
    # Recent fiction and chapter comments for the readings overview strip.
    class Comments
      WINDOW = 14.days
      LIMIT = 3
      SCOPE_SQL = "(commentable_type = 'Fiction' AND commentable_id = :fiction_id) OR " \
                  "(commentable_type = 'Chapter' AND commentable_id IN (:chapter_ids))"

      def initialize(fiction:, user:, chapter_ids:)
        @fiction = fiction
        @user = user
        @chapter_ids = chapter_ids
      end

      def rows
        recent.map { |comment| CommentRow.new(comment:, label: label_for(comment)) }
      end

      private

      attr_reader :fiction, :user, :chapter_ids

      def recent
        Comment
          .where(created_at: WINDOW.ago..)
          .where.not(user_id: user.id)
          .where(SCOPE_SQL, fiction_id: fiction.id, chapter_ids: chapter_ids.presence || [0])
          .includes(:user, :commentable)
          .order(created_at: :desc)
          .limit(LIMIT)
          .to_a
      end

      def label_for(comment)
        case comment.commentable_type
        when 'Fiction' then I18n.t('studio.work_dashboard.comment_on_fiction')
        when 'Chapter' then chapter_label(comment.commentable)
        else comment.commentable_type
        end
      end

      def chapter_label(chapter)
        return I18n.t('studio.work_dashboard.comment_on_chapter_unknown') unless chapter

        I18n.t(
          'studio.work_dashboard.comment_on_chapter',
          number: Chapters::Formatting.format_decimal(chapter.number)
        )
      end
    end
  end
end
