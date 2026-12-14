# frozen_string_literal: true

# An idea a reader proposed with a feature request credit. declined ideas must carry the team's reason (admin_note).
class FeatureRequest < ApplicationRecord
  TITLE_MAX = 120
  DESCRIPTION_MAX = 2000

  belongs_to :user
  belongs_to :buymeacoffee_event, optional: true

  enum :status, {
    submitted: 'submitted', accepted: 'accepted', in_progress: 'in_progress', done: 'done', declined: 'declined'
  }, validate: true

  validates :title, presence: true, length: { maximum: TITLE_MAX }
  validates :description, presence: true, length: { maximum: DESCRIPTION_MAX }
  validates :admin_note, presence: true, if: :declined?
end
