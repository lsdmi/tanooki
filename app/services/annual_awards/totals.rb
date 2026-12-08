# frozen_string_literal: true

module AnnualAwards
  # Headline counts for the year, without any names. Each count goes through the same visibility rules as the awards.
  class Totals
    Result = Data.define(
      :chapters_count, :new_fictions_count, :active_teams_count, :reads_count,
      :thanks_count, :reviews_count, :comments_count, :new_users_count
    )

    def initialize(period:, now: Time.current)
      @period = period
      @now = now
    end

    def call
      Result.new(
        chapters_count: published_chapters.count,
        new_fictions_count: NewFictions.new(period: @period).call.count,
        active_teams_count:,
        reads_count:,
        thanks_count:,
        reviews_count:,
        comments_count:,
        new_users_count:
      )
    end

    private

    def fiction_ids
      @fiction_ids ||= VisibleFictions.relation.select(:id)
    end

    def published_chapters
      @published_chapters ||= ChapterDate.published_in(@period, now: @now).where(fiction_id: fiction_ids)
    end

    def active_teams_count
      ChapterScanlator.where(chapter_id: published_chapters.select(:id)).distinct.count(:scanlator_id)
    end

    def reads_count
      published_chapters.sum(:views)
    end

    def thanks_count
      ChapterThank.where(created_at: @period.range)
                  .joins(:chapter)
                  .where(chapters: { fiction_id: fiction_ids, deleted_at: nil })
                  .count
    end

    def reviews_count = FictionReview.where(created_at: @period.range, fiction_id: fiction_ids).count
    def comments_count = Comment.where(created_at: @period.range).count
    def new_users_count = User.where(created_at: @period.range).count
  end
end
