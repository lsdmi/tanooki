# frozen_string_literal: true

module AnnualAwards
  # The date a chapter counts for: its publish time, or its creation time when `published_at` is blank.
  # A chapter whose publish time is still ahead of `now` is scheduled and does not count yet.
  module ChapterDate
    EXPRESSION = 'COALESCE(chapters.published_at, chapters.created_at)'

    def self.published_in(period, now: Time.current)
      Chapter.not_draft.where(
        "#{EXPRESSION} >= :from AND #{EXPRESSION} < :to AND #{EXPRESSION} <= :now",
        from: period.start_at, to: period.end_at, now:
      )
    end
  end
end
