# frozen_string_literal: true

module Studio
  class TabContent
    # Studio → Сповіщення: comments on the user's publications, chapters and fictions.
    module CommentsLoader
      private

      def preload_chapter_commentable_fictions(comments)
        chapters = comments.filter_map { |comment| comment.commentable if comment.commentable_type == 'Chapter' }
        return if chapters.empty?

        ActiveRecord::Associations::Preloader.new(records: chapters, associations: :fiction).call
      end

      def latest_comments
        Rails.cache.fetch("latest_comments_for_#{user.id}", expires_in: 10.minutes) do
          Comments::InboxCollector.new(user).call
        end
      end
    end
  end
end
