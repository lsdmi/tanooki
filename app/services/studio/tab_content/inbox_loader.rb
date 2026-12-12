# frozen_string_literal: true

module Studio
  class TabContent
    # Studio → Вхідні: comments on your work and open paragraph-error groups in one filtered, paginated list.
    # The cached comments and report groups are merged in Ruby. Authors and digests load only for the visible page,
    # and report groups load only when the chosen filter shows them.
    module InboxLoader
      private

      def notifications_content_loader
        @inbox_last_read_comment_id = user.latest_read_comment_id.to_i
        @inbox_last_read_report_id = user.latest_read_paragraph_report_id.to_i
        load_inbox_page
        user.update(
          latest_read_comment_id: latest_comments.first&.id,
          latest_read_paragraph_report_id: ParagraphReports::InboxCollector.new(user).latest_open_id
        )
      end

      def load_inbox_page
        reports_allowed = ParagraphReportsAccess.allowed?(user)
        @inbox_filter = Inbox.normalize_filter(params[:filter], reports_allowed:)
        inbox = build_inbox(reports_allowed)
        @inbox_counts = inbox.counts
        @pagy, page_entries = pagy_array(inbox.entries(@inbox_filter), limit: Inbox::PAGE_SIZE)
        hydrate_inbox_page(page_entries)
      end

      def build_inbox(reports_allowed)
        @inbox_review_comment_ids = review_comment_ids_for(latest_comments)
        Inbox.new(
          comments: latest_comments,
          report_groups: report_groups_for_inbox(reports_allowed && %w[comments reviews].exclude?(@inbox_filter)),
          report_count: report_count_for_inbox(reports_allowed),
          reports_allowed:,
          review_comment_ids: @inbox_review_comment_ids
        )
      end

      def review_comment_ids_for(comments)
        return Set.new if comments.empty?

        FictionReview.where(comment_id: comments.map(&:id)).pluck(:comment_id).to_set
      end

      def report_groups_for_inbox(needed)
        return [] unless needed

        ParagraphReports::InboxCollector.new(user).groups
      end

      def report_count_for_inbox(reports_allowed)
        return 0 unless reports_allowed

        ParagraphReports::InboxCollector.new(user).group_count
      end

      def hydrate_inbox_page(page_entries)
        @inbox_entries = hydrate_inbox_entries(page_entries)
        preload_chapter_commentable_fictions(@inbox_entries.select(&:comment?).map(&:record))
        @inbox_review_ratings = review_ratings_for(@inbox_entries)
        @paragraph_report_digests = current_digests_for(report_chapters(@inbox_entries))
      end

      def review_ratings_for(entries)
        comments = entries.filter_map { |e| e.record if e.comment? && @inbox_review_comment_ids.include?(e.record.id) }
        return {} if comments.empty?

        ratings = fetch_review_ratings(comments)
        comments.each_with_object({}) do |comment, acc|
          rating = ratings[[comment.user_id, comment.commentable_id]]
          acc[comment.id] = rating if rating
        end
      end

      def fetch_review_ratings(comments)
        FictionRating.where(user_id: comments.map(&:user_id).uniq, fiction_id: comments.map(&:commentable_id).uniq)
                     .pluck(:user_id, :fiction_id, :rating)
                     .to_h { |uid, fid, val| [[uid, fid], val] }
      end

      # The cached inbox holds bare comments. Reload only the visible page with its author and commentable.
      def hydrate_inbox_entries(entries)
        ids = entries.select(&:comment?).map { |entry| entry.record.id }
        return entries if ids.empty?

        fresh = Comment.where(id: ids)
                       .includes(:user, :commentable)
                       .index_by(&:id)
        entries.map do |entry|
          next entry unless entry.comment?

          entry.with(record: fresh.fetch(entry.record.id, entry.record))
        end
      end

      def report_chapters(entries)
        entries.select(&:report?).map { |entry| entry.record.chapter }
      end
    end
  end
end
