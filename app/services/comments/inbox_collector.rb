# frozen_string_literal: true

module Comments
  # Loads comments on the user's publications, chapters, and fictions for studio inbox.
  class InboxCollector
    attr_reader :user

    def initialize(user)
      @user = user
    end

    def call
      (blog_comments + chapter_comments + fiction_comments + threads).sort_by(&:id).reverse.uniq
    end

    def self.blog_scope(user)
      Comment.where(commentable_type: 'Publication', commentable_id: Publication.where(user_id: user.id).select(:id))
             .where.not(user_id: user.id)
    end

    def self.chapter_scope(user)
      chapter_ids = Chapter.joins(:scanlators).where(scanlators: { id: user.scanlators.select(:id) }).select(:id)
      Comment.where(commentable_type: 'Chapter', commentable_id: chapter_ids).where.not(user_id: user.id)
    end

    def self.fiction_scope(user)
      fiction_ids = Fiction.joins(:scanlators).where(scanlators: { id: user.scanlators.select(:id) }).select(:id)
      Comment.where(commentable_type: 'Fiction', commentable_id: fiction_ids).where.not(user_id: user.id)
    end

    def self.thread_scope(user)
      Comment.where.not(user_id: user.id).where(parent_id: user.comments.select(:id))
    end

    private

    def blog_comments
      self.class.blog_scope(user).to_a
    end

    def chapter_comments
      self.class.chapter_scope(user).to_a
    end

    def fiction_comments
      self.class.fiction_scope(user).to_a
    end

    def threads
      self.class.thread_scope(user).to_a
    end
  end
end
