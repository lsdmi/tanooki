# frozen_string_literal: true

# One listener unlocked one chapter with a Baka credit. Repeat listening stays free.
class AudiobookEntitlement < ApplicationRecord
  belongs_to :user
  belongs_to :chapter

  validates :user_id, uniqueness: { scope: :chapter_id }
end
