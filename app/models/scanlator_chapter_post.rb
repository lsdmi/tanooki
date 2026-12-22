# frozen_string_literal: true

# Marks that a team's Telegram channel already handled this chapter release (posted or skipped).
class ScanlatorChapterPost < ApplicationRecord
  belongs_to :scanlator
  belongs_to :chapter

  validates :chapter_id, uniqueness: { scope: :scanlator_id }
end
