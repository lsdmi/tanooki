# frozen_string_literal: true

module Notifications
  # Readers who follow a fiction by reading it: an active ReadingProgress, minus those who muted the fiction, switched
  # notifications off, or belong to the chapter's team (the uploader included). Returns ReadingProgress rows.
  class Subscribers
    def self.for(chapter)
      ReadingProgress.active
                     .joins(:user)
                     .where(fiction_id: chapter.fiction_id, users: { notifications_enabled: true })
                     .where.not(user_id: NotificationMute.where(fiction_id: chapter.fiction_id).select(:user_id))
                     .where.not(user_id: team_user_ids(chapter))
    end

    def self.team_user_ids(chapter)
      scanlator_ids = ChapterScanlator.where(chapter_id: chapter.id).select(:scanlator_id)
      member_ids = ScanlatorUser.where(scanlator_id: scanlator_ids).pluck(:user_id)

      member_ids << chapter.user_id
    end
    private_class_method :team_user_ids
  end
end
