# frozen_string_literal: true

# A reader-facing alert about one chapter. One row per (reader, chapter, kind); fan-out relies on that uniqueness.
class Notification < ApplicationRecord
  # Read or unread, rows older than this are removed by Notifications::PurgeOldJob.
  RETENTION = 90.days

  belongs_to :user
  belongs_to :fiction
  belongs_to :chapter

  enum :kind, { new_chapter: 0 }
  enum :source, { reading: 0 }

  validates :kind, :source, presence: true
  validates :chapter_id, uniqueness: { scope: %i[user_id kind] }
  validate :fiction_matches_chapter

  scope :unread, -> { where(read_at: nil) }

  private

  def fiction_matches_chapter
    return if chapter.nil? || fiction_id == chapter.fiction_id

    errors.add(:fiction, 'must be the fiction of the chapter')
  end
end
